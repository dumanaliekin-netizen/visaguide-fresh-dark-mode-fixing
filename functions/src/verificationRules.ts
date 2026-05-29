// ---------------------------------------------------------------------------
// Verification Rules
//
// Each key is a document "category" that matches the suffix of a document ID.
// Lookup order: exact ID → progressively shorter suffix → fallback.
//
// Examples:
//   us_b1b2_passport        → matches "passport"
//   schengen_de_bank_statement → matches "bank_statement"
//   schengen_de_anmeldung_host → matches "anmeldung_host"
//
// Rules are injected into the Claude prompt as a numbered checklist.
// Claude is instructed to list each FAILED rule in "issues" and how to fix
// it in "suggestions". "isValid" is true only if ALL rules pass.
//
// TODAY is replaced with the actual current date before sending to Claude.
// ---------------------------------------------------------------------------

export interface DocumentRules {
  documentName: string;
  rules: string[];
}

export const VERIFICATION_RULES: Record<string, DocumentRules> = {

  // -------------------------------------------------------------------------
  // PASSPORT
  // Used by: all visa types
  // -------------------------------------------------------------------------
  passport: {
    documentName: 'Passport (biographical data page)',
    rules: [
      'The document shown is clearly a passport — not a national ID, driver\'s license, or other travel document.',
      'The biographical data page (photo + personal details) is fully visible and not obstructed, folded, or cut off.',
      'The passport holder\'s photo is sharp, the face is clearly recognizable.',
      'All key fields are fully readable: full name, date of birth, nationality, passport number, issue date, and expiry date.',
      'The issue date is in the past relative to TODAY.',
      'The expiry date is at least 6 months after TODAY.',
      'The MRZ (machine-readable zone — two lines of coded characters at the bottom of the page) is fully visible and not obstructed.',
      'There are no visible signs of physical damage, tampering, or alteration (e.g., torn pages, liquid damage, altered text).',
    ],
  },

  // -------------------------------------------------------------------------
  // BIOMETRIC PHOTO
  // Used by: all visa types
  // -------------------------------------------------------------------------
  photo: {
    documentName: 'Biometric passport photo',
    rules: [
      'The image shows a passport-style photograph (not a selfie, screenshot, or informal photo).',
      'The background is plain white or near-white with no objects, shadows, or patterns.',
      'The face is centered in the frame and takes up approximately 70–80% of the photo height.',
      'Both eyes are open, clearly visible, and looking directly at the camera.',
      'The face has a neutral or natural expression (no wide smile or squinting).',
      'No hat or headwear is worn (religious coverings are accepted).',
      'No glasses are worn in the photo.',
      'The photo is in color — not black and white, filtered, or heavily edited.',
      'Lighting is even — no harsh shadows across the face.',
      'The full head and top of the shoulders are visible.',
    ],
  },

  // -------------------------------------------------------------------------
  // BANK STATEMENT
  // Used by: all visa types
  // -------------------------------------------------------------------------
  bank_statement: {
    documentName: 'Bank statement',
    rules: [
      'The document has an official bank header or logo and shows the branch or institution name.',
      'The account holder\'s full name matches what is expected for the applicant.',
      'An IBAN, account number, or other account identifier is at least partially visible.',
      'The statement period is shown and the statement end date is within the last 3 months relative to TODAY.',
      'The closing or current balance is shown and is positive (not in overdraft or negative).',
      'Transaction history is present showing regular financial activity (income deposits, regular expenses).',
      'The document does not appear digitally altered — fonts, alignment, and formatting are consistent throughout.',
    ],
  },

  // -------------------------------------------------------------------------
  // EMPLOYMENT LETTER
  // Used by: all visa types
  // -------------------------------------------------------------------------
  employment_letter: {
    documentName: 'Employment letter / work certificate',
    rules: [
      'The letter is on official company letterhead that includes the company name, logo, and contact details.',
      'The employee\'s full name and job title are clearly stated.',
      'The employment start date is mentioned.',
      'The monthly or annual salary/income is stated.',
      'The letter is signed (handwritten or electronic) by an authorized company representative.',
      'The date on the letter is within the last 3 months relative to TODAY.',
      'The letter explicitly states it is issued for visa application purposes, or is clearly a work certificate/confirmation of employment.',
    ],
  },

  // -------------------------------------------------------------------------
  // FLIGHT RESERVATION
  // Used by: all visa types
  // -------------------------------------------------------------------------
  flight_reservation: {
    documentName: 'Flight reservation / itinerary',
    rules: [
      'The document is a flight reservation or itinerary — not a boarding pass or payment receipt.',
      'The passenger name is visible.',
      'Outbound flight details are shown: date, route (origin → destination), airline, and flight number.',
      'Return flight details are also present — this should be a round-trip or multi-city itinerary.',
      'The outbound departure date is in the future relative to TODAY.',
      'A booking reference or PNR code is visible.',
      'The reservation status appears active — not cancelled or expired.',
    ],
  },

  // -------------------------------------------------------------------------
  // TRAVEL INSURANCE
  // Used by: all Schengen visa types (required), UK visitor (recommended)
  // -------------------------------------------------------------------------
  travel_insurance: {
    documentName: 'Travel insurance certificate / policy',
    rules: [
      'The document is a travel insurance policy, certificate, or confirmation letter from an insurance company.',
      'The insured person\'s name is visible.',
      'The coverage start and end dates are shown.',
      'The coverage period must span the full planned travel period (start ≤ trip start, end ≥ trip end).',
      'The minimum coverage for medical emergencies is stated and is at least €30,000 (required for Schengen).',
      'The geographic coverage explicitly includes the Schengen Area or the destination country.',
      'The insurance company name and policy or certificate number are visible.',
      'The document does not appear to be a draft, sample, or test document.',
    ],
  },

  // -------------------------------------------------------------------------
  // ACCOMMODATION PROOF (hotel / Airbnb / host invitation)
  // Used by: Schengen, UK visitor
  // -------------------------------------------------------------------------
  accommodation: {
    documentName: 'Accommodation booking / proof',
    rules: [
      'The document confirms a specific accommodation booking or arrangement.',
      'The guest or visitor\'s name is visible.',
      'The property name and address (at minimum the city and country) are shown.',
      'Check-in and check-out dates are clearly stated.',
      'The check-in date is in the future relative to TODAY.',
      'A booking confirmation number or reference code is present.',
      'The booking appears confirmed — not in a "pending" or "cancelled" state.',
      'The document is from a recognizable source (hotel chain, Airbnb, Booking.com, etc.) or is a signed private invitation/host letter.',
    ],
  },

  // -------------------------------------------------------------------------
  // ACCOMMODATION PROOF — UK specific label
  // -------------------------------------------------------------------------
  accommodation_proof: {
    documentName: 'Accommodation proof (UK)',
    rules: [
      'The document confirms a specific accommodation booking or arrangement.',
      'The guest or visitor\'s name is visible.',
      'The property name and address in the UK are shown.',
      'Check-in and check-out dates are clearly stated.',
      'The check-in date is in the future relative to TODAY.',
      'A booking confirmation number or reference code is present.',
      'The booking appears confirmed — not in a "pending" or "cancelled" state.',
    ],
  },

  // -------------------------------------------------------------------------
  // DS-160 CONFIRMATION PAGE
  // Used by: us_b1b2, us_f1
  // -------------------------------------------------------------------------
  ds160_confirmation: {
    documentName: 'DS-160 nonimmigrant visa application confirmation page',
    rules: [
      'The document is a DS-160 Online Nonimmigrant Visa Application confirmation page.',
      'The applicant\'s full name is visible.',
      'The Application ID (10-character barcode identifier) is present and readable.',
      'The barcode is visible and not obscured.',
      'The page shows "Application Submitted" or equivalent confirmation status.',
      'The submission date is shown.',
    ],
  },

  // -------------------------------------------------------------------------
  // US VISA INTERVIEW APPOINTMENT LETTER
  // Used by: us_b1b2, us_f1
  // -------------------------------------------------------------------------
  interview_appointment: {
    documentName: 'US visa interview appointment confirmation',
    rules: [
      'The document is a US visa interview appointment confirmation.',
      'The applicant\'s name is visible.',
      'The appointment date and time are clearly stated.',
      'The appointment date is in the future relative to TODAY.',
      'The US Embassy or Consulate location is mentioned.',
      'The MRV receipt number or CGI reference number is visible.',
    ],
  },

  // -------------------------------------------------------------------------
  // US VISA FEE (MRV) RECEIPT
  // Used by: us_b1b2, us_f1
  // -------------------------------------------------------------------------
  visa_fee_receipt: {
    documentName: 'US visa application fee (MRV) payment receipt',
    rules: [
      'The document is an MRV (Machine Readable Visa) fee payment receipt or confirmation.',
      'The applicant\'s name is visible.',
      'A transaction ID or receipt number is shown.',
      'The amount paid is visible (standard B1/B2 fee is $185; F-1 fee is $185).',
      'The payment date is shown.',
      'The payment status shows as successful, paid, or confirmed.',
    ],
  },

  // -------------------------------------------------------------------------
  // SEVIS FEE RECEIPT (I-901)
  // Used by: us_f1
  // -------------------------------------------------------------------------
  sevis_receipt: {
    documentName: 'SEVIS I-901 fee payment receipt',
    rules: [
      'The document is an I-901 SEVIS fee payment confirmation.',
      'The student\'s full name is visible.',
      'The SEVIS ID (N-number beginning with "N") is shown.',
      'The school name or school SEVIS code is mentioned.',
      'The amount paid is visible (standard F-1 fee is $350).',
      'A payment confirmation number is present.',
      'The payment status shows as successful or paid.',
    ],
  },

  // -------------------------------------------------------------------------
  // HOTEL RESERVATION
  // Used by: us_b1b2
  // -------------------------------------------------------------------------
  hotel_reservation: {
    documentName: 'Hotel reservation confirmation',
    rules: [
      'The document is a hotel reservation or accommodation booking confirmation.',
      'The guest name is visible.',
      'The hotel name and US address are shown.',
      'Check-in and check-out dates are clearly stated.',
      'The check-in date is in the future relative to TODAY.',
      'A booking confirmation number is present.',
      'The reservation status is confirmed.',
    ],
  },

  // -------------------------------------------------------------------------
  // TRAVEL ITINERARY
  // Used by: us_b1b2, uk_visitor
  // -------------------------------------------------------------------------
  travel_itinerary: {
    documentName: 'Travel itinerary',
    rules: [
      'The document is a travel itinerary or day-by-day trip plan.',
      'The traveler\'s name or intended visitor is mentioned.',
      'The overall travel period (start and end dates) is visible.',
      'The itinerary covers the full planned trip — arrival to departure.',
      'Planned destinations, cities, or activities are listed.',
      'The itinerary is consistent with a genuine tourism or business visit.',
    ],
  },

  // -------------------------------------------------------------------------
  // PREVIOUS VISAS (passport pages with visa stamps)
  // Used by: us_b1b2
  // -------------------------------------------------------------------------
  previous_visas: {
    documentName: 'Previous visa stamps or labels',
    rules: [
      'The image shows a passport page containing a visa stamp, sticker, or label.',
      'The issuing country and visa type are readable.',
      'The date of issue and expiry date are visible.',
      'The number of permitted entries (single, double, multiple) is shown.',
      'The visa appears genuine — consistent ink, fonts, and security features expected for official visa documents.',
    ],
  },

  // -------------------------------------------------------------------------
  // TIES TO TURKEY / HOME COUNTRY
  // Used by: us_b1b2, us_f1
  // -------------------------------------------------------------------------
  ties_to_turkey: {
    documentName: 'Proof of ties to home country (Turkey)',
    rules: [
      'The document provides evidence of significant ties to Turkey that motivate the applicant\'s return.',
      'Acceptable document types include: property deed (tapu), employment contract, tax certificate, business registration, family registration (nüfus cüzdanı or aile cüzdanı), or similar official document.',
      'The applicant\'s name is mentioned in the document.',
      'The document appears official — it has letterhead, stamps, official signatures, or is government-issued.',
      'If the document is in Turkish, a translation is not required for this check, but the document type should be identifiable.',
    ],
  },

  // -------------------------------------------------------------------------
  // PURPOSE / COVER LETTER
  // Used by: uk_visitor, Schengen (cover letter)
  // -------------------------------------------------------------------------
  purpose_letter: {
    documentName: 'Purpose of visit / cover letter',
    rules: [
      'The document is a typed letter (not handwritten).',
      'It is addressed to the relevant embassy or consulate.',
      'The applicant\'s full name is stated.',
      'The purpose of travel is clearly and specifically explained.',
      'Travel dates (intended arrival and departure) are mentioned.',
      'The letter is signed and dated.',
      'The date on the letter is within 2 months of TODAY.',
    ],
  },

  cover_letter: {
    documentName: 'Cover letter for visa application',
    rules: [
      'The document is a typed letter (not handwritten).',
      'The applicant\'s full name is stated.',
      'The purpose of travel is clearly and specifically explained.',
      'Travel dates (intended arrival and departure) are mentioned.',
      'The letter is signed and dated.',
      'The date on the letter is within 2 months of TODAY.',
    ],
  },

  // -------------------------------------------------------------------------
  // TRAVEL HISTORY (previous passport stamps)
  // Used by: uk_visitor
  // -------------------------------------------------------------------------
  travel_history: {
    documentName: 'Previous travel history (passport stamps)',
    rules: [
      'The image shows passport pages containing entry/exit stamps or visa endorsements.',
      'The countries visited and approximate dates are readable from the stamps.',
      'The stamps appear genuine — consistent with official immigration stamps.',
      'The pages shown are from a valid passport (the passport number or holder details are partially visible).',
    ],
  },

  // -------------------------------------------------------------------------
  // UK VISITOR — SPECIFIC DOCUMENTS
  // -------------------------------------------------------------------------
  uk_visitor_purpose_letter: {
    documentName: 'UK visitor purpose of visit letter',
    rules: [
      'The document is a typed letter (not handwritten).',
      'It is addressed to UK Visas and Immigration (UKVI) or the UK embassy/consulate.',
      'The applicant\'s full name is stated.',
      'The purpose of the UK visit is clearly and specifically explained.',
      'Intended travel dates and duration of stay are mentioned.',
      'The letter is signed and dated.',
      'The date on the letter is within 2 months of TODAY.',
    ],
  },

  // -------------------------------------------------------------------------
  // UNIVERSITY ACCEPTANCE LETTER
  // Used by: us_f1
  // -------------------------------------------------------------------------
  acceptance_letter: {
    documentName: 'University acceptance letter',
    rules: [
      'The document is an official acceptance or admission letter from a US university or educational institution.',
      'The institution\'s name and letterhead (logo, address) are visible.',
      'The student\'s full name is clearly stated.',
      'The program of study and degree level (bachelor\'s, master\'s, PhD, etc.) are mentioned.',
      'The program start date is shown and is in the future or within the current academic year relative to TODAY.',
      'The letter is signed by an admissions officer, registrar, or other authorized institutional representative.',
    ],
  },

  // -------------------------------------------------------------------------
  // I-20 FORM
  // Used by: us_f1
  // -------------------------------------------------------------------------
  i20: {
    documentName: 'Form I-20 (Certificate of Eligibility for Nonimmigrant Student Status)',
    rules: [
      'The document is a SEVIS Form I-20.',
      'The student\'s full name, date of birth, and country of birth are visible.',
      'The SEVIS ID (N-number starting with "N") is shown.',
      'The school\'s official name and address are visible.',
      'The program start date and program end date are shown.',
      'The program start date is consistent with the upcoming academic term relative to TODAY.',
      'The financial information section shows sufficient funding.',
      'The DSO (Designated School Official) has signed the form.',
      'The document does not appear altered or tampered with.',
    ],
  },

  // -------------------------------------------------------------------------
  // ACADEMIC TRANSCRIPTS
  // Used by: us_f1
  // -------------------------------------------------------------------------
  academic_transcripts: {
    documentName: 'Academic transcripts',
    rules: [
      'The document is an official academic transcript from an educational institution.',
      'The institution\'s name and official seal or stamp are visible.',
      'The student\'s full name is shown.',
      'Course names and grades, scores, or marks are listed.',
      'The transcript is authenticated — it has an official stamp, seal, signature, or is clearly printed on official letterhead.',
      'The academic period or semesters/years covered are indicated.',
    ],
  },

  // -------------------------------------------------------------------------
  // ENGLISH LANGUAGE TEST SCORES
  // Used by: us_f1
  // -------------------------------------------------------------------------
  english_scores: {
    documentName: 'English language test score report (TOEFL / IELTS / Duolingo)',
    rules: [
      'The document is an official score report from TOEFL, IELTS, Duolingo English Test, or a similar recognized language exam.',
      'The test taker\'s full name is visible.',
      'The test date is shown.',
      'The test date is within the last 2 years relative to TODAY (most score reports expire after 2 years).',
      'The overall score and individual subscores (reading, writing, listening, speaking) are all visible.',
      'The document appears to be an official printout or certificate — not a screenshot from an app.',
    ],
  },

  // -------------------------------------------------------------------------
  // FINANCIAL PROOF (F-1 sponsorship / funding)
  // Used by: us_f1
  // -------------------------------------------------------------------------
  financial_proof: {
    documentName: 'Financial support proof',
    rules: [
      'The document provides evidence of sufficient funding to cover tuition and living expenses in the US.',
      'Acceptable documents: bank statement, sponsor letter with bank statement, scholarship award letter, or financial guarantee letter.',
      'The account holder\'s or sponsor\'s name is clearly visible.',
      'The available balance or committed funding amount is shown.',
      'If a bank statement: the document is recent — statement period end date is within 3 months of TODAY.',
      'If a sponsor or scholarship letter: it is signed, on official letterhead, and specifies the amount committed.',
    ],
  },

  // -------------------------------------------------------------------------
  // GERMANY-SPECIFIC: HOST SPONSORSHIP / ANMELDUNG
  // Used by: schengen_de
  // -------------------------------------------------------------------------
  anmeldung_host: {
    documentName: 'German host sponsorship declaration (Verpflichtungserklärung) or registration',
    rules: [
      'The document is a German "Verpflichtungserklärung" (sponsorship/guarantee declaration) or the host\'s Anmeldung (official residence registration certificate).',
      'The host\'s full name and German address are visible.',
      'The document is issued or stamped by a German authority (Ausländerbehörde or Einwohnermeldeamt).',
      'Official stamps, reference numbers, or authority signatures are present.',
      'If a Verpflichtungserklärung: the visitor\'s name is mentioned and the duration of stay is indicated.',
    ],
  },

  // -------------------------------------------------------------------------
  // FRANCE-SPECIFIC: ATTESTATION D'ACCUEIL
  // Used by: schengen_fr
  // -------------------------------------------------------------------------
  attestation_accueil: {
    documentName: 'French accommodation certificate (Attestation d\'Accueil)',
    rules: [
      'The document is a French "Attestation d\'Accueil" (accommodation certificate for hosting a foreign visitor).',
      'The host\'s full name and French address are visible.',
      'The visitor\'s name is mentioned on the document.',
      'The document bears the official stamp of the issuing municipality (mairie or town hall).',
      'A reference or registration number issued by the municipality is present.',
      'The intended stay period is indicated.',
    ],
  },

  // -------------------------------------------------------------------------
  // SCHENGEN APPLICATION FORM
  // -------------------------------------------------------------------------
  application_form: {
    documentName: 'Schengen visa application form',
    rules: [
      'The document is a completed Schengen visa application form.',
      'The applicant\'s full name, date of birth, and nationality are visible.',
      'The travel purpose and intended travel dates are filled in.',
      'The form appears fully completed — no large blank required sections.',
      'The applicant\'s signature is present on the form.',
      'If a date is shown, it is within 3 months of TODAY (forms should be recently completed).',
    ],
  },

};

// ---------------------------------------------------------------------------
// Lookup helper — used by verifyDocument.ts
// ---------------------------------------------------------------------------

/**
 * Returns the rules for a given document ID.
 *
 * Lookup priority:
 *   1. Exact match  (e.g. "schengen_de_anmeldung_host" → "anmeldung_host" after stripping)
 *   2. Progressive suffix match (strips leading segments one by one)
 *   3. Returns null if nothing matches — caller should fall back to generic prompt
 */
export function getRulesForDocument(documentId: string): DocumentRules | null {
  // 1. Exact match
  if (VERIFICATION_RULES[documentId]) return VERIFICATION_RULES[documentId];

  // 2. Progressive suffix: try "b1b2_passport", then "passport"
  const parts = documentId.split('_');
  for (let i = 1; i < parts.length; i++) {
    const suffix = parts.slice(i).join('_');
    if (VERIFICATION_RULES[suffix]) return VERIFICATION_RULES[suffix];
  }

  return null;
}
