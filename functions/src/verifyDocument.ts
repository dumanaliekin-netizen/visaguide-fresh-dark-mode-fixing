// Migration note (2026-05-28): Converted from onCall to onDocumentWritten
// Firestore trigger. The function now reacts to status='pendingVerification'
// on a submission document and writes the result back into that same document,
// so the Flutter UI's Firestore listener on the submission's `status` field
// resolves correctly. The separate `verifications` collection is no longer used.

import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import * as admin from 'firebase-admin';
import Anthropic from '@anthropic-ai/sdk';
import { getRulesForDocument } from './verificationRules';

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

interface VerificationResult {
  isValid: boolean;
  confidence: number;
  issues: string[];
  suggestions: string[];
  rawAnalysis: string;
}

// ---------------------------------------------------------------------------
// Rate-limit helpers
// ---------------------------------------------------------------------------

// Maximum number of AI verification calls a single user may make per hour.
const MAX_VERIFICATIONS_PER_HOUR = 10;

/**
 * Enforces the per-user hourly rate limit using a single-document transaction
 * on `users/{userId}` (field `verificationTimes: number[]`).
 *
 * No composite index is required because we read and write one document only.
 * The transaction is atomic: read → filter → count → conditionally append → write.
 */
async function checkRateLimit(userId: string): Promise<void> {
  const db = admin.firestore();
  const userRef = db.collection('users').doc(userId);
  const oneHourAgo = Date.now() - 60 * 60 * 1000;

  await db.runTransaction(async (tx) => {
    const userSnap = await tx.get(userRef);

    // Retrieve existing timestamps (document may not exist yet).
    const existing: number[] = userSnap.exists
      ? ((userSnap.data() as Record<string, unknown>)['verificationTimes'] as number[] ?? [])
      : [];

    // Drop timestamps older than one hour.
    const filteredTimes = existing.filter((t) => t >= oneHourAgo);

    if (filteredTimes.length >= MAX_VERIFICATIONS_PER_HOUR) {
      throw new Error(
        `Rate limit exceeded: maximum ${MAX_VERIFICATIONS_PER_HOUR} verifications per hour.`
      );
    }

    // Append the current timestamp and persist.
    filteredTimes.push(Date.now());

    // set with merge:true works whether or not the document already exists.
    tx.set(userRef, { verificationTimes: filteredTimes }, { merge: true });
  });
}

// ---------------------------------------------------------------------------
// Image download helper
// ---------------------------------------------------------------------------

/**
 * Downloads the file at `storagePath` from the default Storage bucket and
 * returns its contents as a base64-encoded string together with the detected
 * MIME type (defaulting to "image/jpeg" when it cannot be determined).
 *
 * `storagePath` must be the GCS object path inside the bucket, e.g.
 *   documents/uid123/app456/doc789/1716900000000.jpg
 * (the value stored in the submission document's `storagePath` field —
 * NOT a gs:// or https:// download URL).
 */
async function downloadImageAsBase64(
  storagePath: string
): Promise<{ base64: string; mimeType: string }> {
  const bucket = admin.storage().bucket();
  const file = bucket.file(storagePath);

  const [metadata] = await file.getMetadata();
  const mimeType: string =
    typeof metadata.contentType === 'string' && metadata.contentType.length > 0
      ? metadata.contentType
      : 'image/jpeg';

  const [buffer] = await file.download();
  const base64 = buffer.toString('base64');

  return { base64, mimeType };
}

// ---------------------------------------------------------------------------
// Claude prompt builders
// ---------------------------------------------------------------------------

// Cacheable: role + date + document context + rules + response format.
// Everything here is static for a given (documentType, visaType, date) tuple.
// Language is intentionally excluded — it goes in the non-cached user message
// so cache hits are shared across all language variants.
function buildSystemPrompt(
  documentType: string,
  visaType: string,
  todayDate: string,
  rules: string[] | null
): string {
  const docDesc = documentType || 'document';
  const visaDesc = visaType || 'visa';

  const checklistSection = rules && rules.length > 0
    ? `Verification checklist — check EACH item against the image:\n` +
      rules.map((r, i) => `${i + 1}. ${r}`).join('\n') + '\n\n'
    : `Verify that this document is valid, genuine-looking, and appropriate ` +
      `for a ${docDesc} for a ${visaDesc} visa application.\n\n`;

  return (
    `You are a visa document verification expert.\n\n` +
    `TODAY'S DATE: ${todayDate}\n` +
    `Use this date as your reference for ALL date-related checks (expiry, issue date, recency, etc.).\n\n` +
    `Document type: ${docDesc}\n` +
    `Visa type: ${visaDesc}\n\n` +
    checklistSection +
    `Respond with ONLY a JSON object (no markdown, no explanation outside the JSON):\n` +
    `{\n` +
    `  "isValid": boolean,\n` +
    `  "confidence": number (0.0–1.0),\n` +
    `  "issues": string[],\n` +
    `  "suggestions": string[],\n` +
    `  "rawAnalysis": string\n` +
    `}\n\n` +
    `Rules for filling the JSON:\n` +
    `- "isValid": true only if ALL checklist items pass.\n` +
    `- "issues": list each failed checklist item concisely.\n` +
    `- "suggestions": one actionable fix per issue, same order as issues.\n` +
    `- "rawAnalysis": brief 1–2 sentence overall assessment.`
  );
}

// Not cached: language changes per user, so it travels with the image in the
// user message rather than the system block.
function buildLanguageInstruction(language: string): string {
  if (language === 'tr') {
    return 'Tüm metin alanlarını (issues, suggestions, rawAnalysis) Türkçe olarak yaz.';
  }
  if (language === 'ar') {
    return 'اكتب جميع حقول النص (issues وsuggestions وrawAnalysis) باللغة العربية.';
  }
  return 'Write all text fields (issues, suggestions, rawAnalysis) in English.';
}

// ---------------------------------------------------------------------------
// Firestore trigger — Cloud Function
// ---------------------------------------------------------------------------

/**
 * Triggered whenever a document is written under:
 *   users/{userId}/applications/{appId}/submissions/{docId}
 *
 * Runs the Claude vision verification pipeline only when the submission's
 * `status` field equals `'pendingVerification'`. On completion it updates
 * the same submission document with the final status and verificationResult,
 * which unblocks the Flutter UI's real-time listener.
 */
export const verifyDocument = onDocumentWritten(
  {
    document:
      'users/{userId}/applications/{appId}/submissions/{docId}',
    secrets: ['ANTHROPIC_API_KEY'],
  },
  async (event) => {
    // 1. Guard: skip deletes -------------------------------------------------
    const afterSnap = event.data?.after;
    if (!afterSnap || !afterSnap.exists) {
      return;
    }

    const submissionData = afterSnap.data() as Record<string, unknown>;

    // 2. Guard: only act on pendingVerification status -----------------------
    if (submissionData['status'] !== 'pendingVerification') {
      return;
    }

    const { userId, appId, docId } = event.params;
    const db = admin.firestore();
    const submissionRef = db
      .collection('users')
      .doc(userId)
      .collection('applications')
      .doc(appId)
      .collection('submissions')
      .doc(docId);

    // Helper: write an error result back to the submission document.
    const writeError = async (message: string): Promise<void> => {
      await submissionRef.update({
        status: 'rejected',
        verificationResult: {
          isValid: false,
          confidence: 0,
          issues: [`Verification failed: ${message}`],
          suggestions: [],
          rawAnalysis: '',
        },
        verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    };

    // 3. Enforce per-user rate limit -----------------------------------------
    try {
      await checkRateLimit(userId);
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      console.warn(`Rate limit hit for user ${userId}:`, message);
      await writeError(message);
      return;
    }

    // 4. Read required fields from submission document -----------------------
    const storagePath = submissionData['storagePath'] as string | undefined;
    if (!storagePath) {
      console.error(
        `Submission ${docId} is missing 'storagePath'. Cannot verify.`
      );
      await writeError("Submission document is missing the 'storagePath' field.");
      return;
    }

    const documentType = (submissionData['documentType'] as string) || '';
    const visaType = (submissionData['visaType'] as string) || '';
    const language = (submissionData['language'] as string) || 'en';

    // Current date injected into prompt so Claude uses the right reference for date checks.
    const todayDate = new Date().toISOString().split('T')[0]; // YYYY-MM-DD

    // Look up per-document verification rules.
    const docRules = getRulesForDocument(docId);
    const rules = docRules?.rules ?? null;

    // 5. Download image from Storage -----------------------------------------
    let base64Image: string;
    let mimeType: string;

    try {
      const result = await downloadImageAsBase64(storagePath);
      base64Image = result.base64;
      mimeType = result.mimeType;
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      console.error(`Storage download failed for path '${storagePath}':`, err);
      await writeError(`Could not retrieve the document image from Storage: ${message}`);
      return;
    }

    // 6. Validate Anthropic API key ------------------------------------------
    const apiKey = process.env.ANTHROPIC_API_KEY;
    if (!apiKey) {
      console.error('ANTHROPIC_API_KEY secret is not configured.');
      await writeError('Server configuration error: missing API key.');
      return;
    }

    const anthropic = new Anthropic({ apiKey });

    // 7. Call Anthropic Claude API (with prompt caching) ----------------------
    //
    // Cache layout:
    //   system  [cache_control: ephemeral] — role + date + rules + format
    //   user    [image, language instruction] — never cached (image is unique)
    //
    // Cache key = model + system text. Two users verifying the same document
    // type on the same day within the 5-minute TTL window will share the cached
    // system prompt, saving ~90% on those input tokens.
    let verificationResult: VerificationResult;

    try {
      const response = await anthropic.messages.create({
        model: 'claude-sonnet-4-6',
        max_tokens: 1024,
        system: [
          {
            type: 'text',
            text: buildSystemPrompt(documentType, visaType, todayDate, rules),
            cache_control: { type: 'ephemeral' },
          },
        ],
        messages: [
          {
            role: 'user',
            content: [
              {
                type: 'image',
                source: {
                  type: 'base64',
                  media_type: mimeType as
                    | 'image/jpeg'
                    | 'image/png'
                    | 'image/gif'
                    | 'image/webp',
                  data: base64Image,
                },
              },
              {
                type: 'text',
                text: buildLanguageInstruction(language),
              },
            ],
          },
        ],
      });

      // Log token usage so cache hits are visible in Cloud Function logs.
      const usage = response.usage as unknown as Record<string, number>;
      console.log(
        `Token usage — input: ${usage['input_tokens']}, ` +
        `output: ${usage['output_tokens']}, ` +
        `cache_write: ${usage['cache_creation_input_tokens'] ?? 0}, ` +
        `cache_read: ${usage['cache_read_input_tokens'] ?? 0}`
      );

      // 8. Parse JSON response from Claude ------------------------------------
      const rawText =
        response.content[0].type === 'text' ? response.content[0].text : '';

      try {
        verificationResult = JSON.parse(rawText) as VerificationResult;
      } catch {
        console.error('Claude returned a non-JSON response:', rawText);
        await writeError('AI response could not be parsed. Please try again.');
        return;
      }
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      console.error('Anthropic API call failed:', err);
      await writeError(`AI verification service error: ${message}`);
      return;
    }

    // 9. Write result back into the submission document ----------------------
    // `status` is set based on isValid so the Flutter listener resolves.
    // `verifiedAt` is a server timestamp — never DateTime.now() on the client.
    await submissionRef.update({
      status: verificationResult.isValid ? 'verified' : 'rejected',
      verificationResult: {
        isValid: verificationResult.isValid,
        confidence: verificationResult.confidence,
        issues: verificationResult.issues,
        suggestions: verificationResult.suggestions,
        rawAnalysis: verificationResult.rawAnalysis,
      },
      verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(
      `Verification complete for submission ${docId} ` +
        `(user=${userId}, app=${appId}): ` +
        `isValid=${verificationResult.isValid}, ` +
        `confidence=${verificationResult.confidence}`
    );
  }
);
