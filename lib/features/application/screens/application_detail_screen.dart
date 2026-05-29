import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/widgets/status_badge.dart';

class ApplicationDetailScreen extends ConsumerWidget {
  const ApplicationDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final lang = ref.watch(languageProvider);
    final appAsync = ref.watch(singleApplicationProvider(id));
    final submissionsAsync = ref.watch(documentSubmissionsProvider(id));

    return appAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              tr.t('error_unknown'),
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      data: (app) {
        if (app == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(tr.t('error_unknown'), style: AppTextStyles.bodyMedium),
            ),
          );
        }

        final visaReq = visaRequirements.firstWhere(
          (v) => v.visaTypeId == app.visaTypeId,
          orElse: () => VisaRequirement(
            visaTypeId: app.visaTypeId,
            nameEn: app.visaTypeId,
            nameTr: app.visaTypeId,
            nameAr: app.visaTypeId,
            documents: const [],
          ),
        );

        final visaName = switch (lang) {
          'en' => visaReq.nameEn,
          'ar' => visaReq.nameAr,
          _ => visaReq.nameTr,
        };

        final requiredDocs =
            visaReq.documents.where((d) => d.isRequired).toList();
        final optionalDocs =
            visaReq.documents.where((d) => !d.isRequired).toList();

        final submissions = submissionsAsync.whenData((s) => s).valueOrNull ?? {};

        final completedCount = visaReq.documents
            .where((d) =>
                submissions[d.id]?.status == DocumentStatus.verified ||
                submissions[d.id]?.status == DocumentStatus.uploaded ||
                submissions[d.id]?.status == DocumentStatus.pendingVerification)
            .length;
        final totalCount = visaReq.documents.length;
        final progressFraction =
            totalCount > 0 ? completedCount / totalCount : 0.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(visaName),
            backgroundColor: AppColors.surface,
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _ProgressHeader(
                  completed: completedCount,
                  total: totalCount,
                  fraction: progressFraction,
                ),
              ),
              if (requiredDocs.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(label: tr.t('documents_required')),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final doc = requiredDocs[index];
                      return _DocumentTile(
                        doc: doc,
                        lang: lang,
                        submission: submissions[doc.id],
                        onTap: () => context
                            .push('/application/$id/document/${doc.id}'),
                      );
                    },
                    childCount: requiredDocs.length,
                  ),
                ),
              ],
              if (optionalDocs.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(label: tr.t('documents_optional')),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final doc = optionalDocs[index];
                      return _DocumentTile(
                        doc: doc,
                        lang: lang,
                        submission: submissions[doc.id],
                        onTap: () => context
                            .push('/application/$id/document/${doc.id}'),
                      );
                    },
                    childCount: optionalDocs.length,
                  ),
                ),
              ],
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xl),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.completed,
    required this.total,
    required this.fraction,
  });

  final int completed;
  final int total;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed / $total',
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                '${(fraction * 100).round()}%',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius:
                const BorderRadius.all(Radius.circular(AppRadius.full)),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: AppColors.shimmer,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Text(
        label,
        style: AppTextStyles.titleMedium.copyWith(
          color: AppColors.textSecondary,
          letterSpacing: 0.4,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.doc,
    required this.lang,
    required this.submission,
    required this.onTap,
  });

  final DocumentRequirement doc;
  final String lang;
  final DocumentSubmission? submission;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = switch (lang) {
      'en' => doc.nameEn,
      'ar' => doc.nameAr,
      _ => doc.nameTr,
    };

    final status = submission?.status ?? DocumentStatus.pending;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                _CategoryIcon(category: doc.category),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.titleMedium,
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _DocumentStatusBadge(status: status),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textHint,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      'identity' => Icons.badge_outlined,
      'financial' => Icons.account_balance_outlined,
      'travel' => Icons.flight_outlined,
      'employment' => Icons.work_outline,
      'academic' => Icons.school_outlined,
      'insurance' => Icons.health_and_safety_outlined,
      'form' => Icons.description_outlined,
      _ => Icons.insert_drive_file_outlined,
    };

    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: AppColors.shimmer,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      child: Icon(icon, size: 20, color: AppColors.primary),
    );
  }
}

/// A local status badge that also handles [DocumentStatus.pendingVerification].
/// The shared [StatusBadge] widget only handles the subset shown in the
/// Firestore model; this widget covers all five enum values.
class _DocumentStatusBadge extends ConsumerWidget {
  const _DocumentStatusBadge({required this.status});

  final DocumentStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (status == DocumentStatus.pendingVerification) {
      final tr = ref.watch(translationsProvider);
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.secondary.withAlpha(26),
          borderRadius:
              const BorderRadius.all(Radius.circular(AppRadius.full)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              tr.t('document_status_pending_verification'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      );
    }
    return StatusBadge(status: status);
  }
}
