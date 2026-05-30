import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/application.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/features/home/providers/home_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final lang = ref.watch(languageProvider);
    final applicationsAsync = ref.watch(applicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('my_uploaded_docs')),
        elevation: 0,
      ),
      body: applicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              tr.t('error_unknown'),
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (applications) => applications.isEmpty
            ? _EmptyState(tr: tr)
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: applications.length,
                itemBuilder: (context, index) => _AppDocumentsSection(
                  app: applications[index],
                  tr: tr,
                  lang: lang,
                ),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              tr.t('no_uploaded_docs'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () => context.push('/application/new'),
                child: Text(tr.t('new_application')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Per-application section
// ---------------------------------------------------------------------------

class _AppDocumentsSection extends ConsumerWidget {
  const _AppDocumentsSection({
    required this.app,
    required this.tr,
    required this.lang,
  });

  final Application app;
  final Map<String, String> tr;
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submissionsAsync = ref.watch(documentSubmissionsProvider(app.id));

    return submissionsAsync.when(
      loading: () => _shimmerSection(context),
      error: (_, __) => const SizedBox.shrink(),
      data: (submissions) {
        final uploaded = submissions.entries
            .where((e) => e.value.status != DocumentStatus.pending)
            .toList();

        if (uploaded.isEmpty) return const SizedBox.shrink();

        final visaReq = visaRequirements
            .where((v) => v.visaTypeId == app.visaTypeId)
            .firstOrNull;

        final visaLabel = app.visaTypeId.startsWith('schengen_')
            ? visaDisplayName(app.visaTypeId, lang)
            : tr.t('visa_${app.visaTypeId}');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    _flagEmoji(app.visaTypeId),
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      visaLabel,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppRadius.full),
                      ),
                    ),
                    child: Text(
                      '${uploaded.length}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...uploaded.map((entry) {
              final docId = entry.key;
              final submission = entry.value;
              final docReq = visaReq?.documents
                  .where((d) => d.id == docId)
                  .firstOrNull;
              final docName = switch (lang) {
                'ar' => docReq?.nameAr ?? docId,
                'en' => docReq?.nameEn ?? docId,
                _ => docReq?.nameTr ?? docId,
              };
              final category = docReq?.category ?? 'other';
              return _UploadedDocTile(
                docName: docName,
                category: category,
                submission: submission,
                appId: app.id,
                docId: docId,
                tr: tr,
              );
            }),
            const Divider(
              height: 1,
              indent: AppSpacing.md,
              endIndent: AppSpacing.md,
            ),
          ],
        );
      },
    );
  }

  String _flagEmoji(String visaTypeId) {
    if (visaTypeId.startsWith('us_')) return '\u{1F1FA}\u{1F1F8}';
    if (visaTypeId == 'uk_visitor') return '\u{1F1EC}\u{1F1E7}';
    if (visaTypeId.startsWith('schengen_')) return '\u{1F1EA}\u{1F1FA}';
    return '\u{1F30D}';
  }

  Widget _shimmerSection(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (i) => Container(
          height: 64,
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Individual document tile
// ---------------------------------------------------------------------------

class _UploadedDocTile extends StatelessWidget {
  const _UploadedDocTile({
    required this.docName,
    required this.category,
    required this.submission,
    required this.appId,
    required this.docId,
    required this.tr,
  });

  final String docName;
  final String category;
  final DocumentSubmission submission;
  final String appId;
  final String docId;
  final Map<String, String> tr;

  static IconData _categoryIcon(String category) => switch (category) {
        'identity' => Icons.badge_outlined,
        'financial' => Icons.account_balance_outlined,
        'travel' => Icons.flight_outlined,
        'employment' => Icons.work_outline,
        'academic' => Icons.school_outlined,
        'insurance' => Icons.health_and_safety_outlined,
        'form' => Icons.description_outlined,
        _ => Icons.insert_drive_file_outlined,
      };

  ({Color color, String label, IconData icon}) _statusInfo(BuildContext context) =>
      switch (submission.status) {
        DocumentStatus.uploaded => (
            color: Theme.of(context).colorScheme.primary,
            label: tr.t('document_status_uploaded'),
            icon: Icons.cloud_done_rounded,
          ),
        DocumentStatus.pendingVerification => (
            color: AppColors.warning,
            label: tr.t('document_status_pending_verification'),
            icon: Icons.pending_rounded,
          ),
        DocumentStatus.verified => (
            color: AppColors.success,
            label: tr.t('document_status_verified'),
            icon: Icons.verified_rounded,
          ),
        DocumentStatus.rejected => (
            color: AppColors.error,
            label: tr.t('document_status_rejected'),
            icon: Icons.cancel_rounded,
          ),
        _ => (
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            label: tr.t('document_status_pending'),
            icon: Icons.circle_outlined,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        elevation: 1,
        shadowColor: AppColors.cardShadow,
        child: InkWell(
          onTap: () => context.push('/application/$appId/document/$docId'),
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md - 4),
            child: Row(
              children: [
                // Category icon container
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
                  ),
                  child: Icon(
                    _categoryIcon(category),
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Doc name + status label
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        docName,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        status.label,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: status.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Status icon
                Icon(status.icon, size: 18, color: status.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
