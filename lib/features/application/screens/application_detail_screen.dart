import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';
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

        // Appointment date & urgency computations
        final appointmentDate = app.appointmentDate;
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final daysUntil = appointmentDate?.difference(today).inDays;

        final verifiedCount = visaReq.documents
            .where((d) => submissions[d.id]?.status == DocumentStatus.verified)
            .length;
        final unverifiedCount = totalCount - verifiedCount;

        // Sorting helpers
        final shouldSort =
            daysUntil != null && daysUntil <= 30 && daysUntil >= 0;

        DocumentStatus docStatus(String docId) =>
            submissions[docId]?.status ?? DocumentStatus.pending;

        int sortKey(DocumentRequirement d) {
          final s = docStatus(d.id);
          if (s == DocumentStatus.verified) return 2;
          if (s == DocumentStatus.uploaded ||
              s == DocumentStatus.pendingVerification) {
            return 1;
          }
          return 0;
        }

        final requiredDocs =
            visaReq.documents.where((d) => d.isRequired).toList();
        final optionalDocs =
            visaReq.documents.where((d) => !d.isRequired).toList();

        final sortedRequired = shouldSort
            ? (requiredDocs.toList()
              ..sort((a, b) => sortKey(a).compareTo(sortKey(b))))
            : requiredDocs;

        final sortedOptional = shouldSort
            ? (optionalDocs.toList()
              ..sort((a, b) => sortKey(a).compareTo(sortKey(b))))
            : optionalDocs;

        return Scaffold(
          appBar: AppBar(
            title: Text(visaName),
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
              SliverToBoxAdapter(
                child: _AppointmentDateCard(
                  appId: app.id,
                  appointmentDate: appointmentDate,
                  unverifiedCount: unverifiedCount,
                ),
              ),
              SliverToBoxAdapter(
                child: _UrgencyBanner(
                  daysUntil: daysUntil,
                  unverifiedCount: unverifiedCount,
                  totalCount: totalCount,
                  tr: tr,
                ),
              ),
              if (sortedRequired.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(label: tr.t('documents_required')),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final doc = sortedRequired[index];
                      return _DocumentTile(
                        doc: doc,
                        lang: lang,
                        submission: submissions[doc.id],
                        onTap: () => context
                            .push('/application/$id/document/${doc.id}'),
                      );
                    },
                    childCount: sortedRequired.length,
                  ),
                ),
              ],
              if (sortedOptional.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(label: tr.t('documents_optional')),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final doc = sortedOptional[index];
                      return _DocumentTile(
                        doc: doc,
                        lang: lang,
                        submission: submissions[doc.id],
                        onTap: () => context
                            .push('/application/$id/document/${doc.id}'),
                      );
                    },
                    childCount: sortedOptional.length,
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

class _AppointmentDateCard extends ConsumerWidget {
  const _AppointmentDateCard({
    required this.appId,
    required this.appointmentDate,
    required this.unverifiedCount,
  });

  final String appId;
  final DateTime? appointmentDate;
  final int unverifiedCount;

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final tr = ref.read(translationsProvider);
    final initial =
        (appointmentDate != null && appointmentDate!.isAfter(DateTime.now()))
            ? appointmentDate!
            : DateTime.now().add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      helpText: tr.t('appointment_select_date'),
    );
    if (picked == null) return;
    await ref
        .read(appointmentDateUpdaterProvider.notifier)
        .setDate(appId, picked);
    await NotificationService.scheduleAppointmentReminders(
        appId, picked, unverifiedCount);
  }

  Future<void> _clearDate(WidgetRef ref) async {
    await ref
        .read(appointmentDateUpdaterProvider.notifier)
        .setDate(appId, null);
    await NotificationService.cancelAppointmentReminders(appId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysUntil = appointmentDate?.difference(today).inDays;

    Color countdownColor = AppColors.textHint;
    String countdownText = tr.t('appointment_add_date_prompt');

    if (appointmentDate != null) {
      final days = daysUntil!;
      if (days < 0) {
        countdownColor = AppColors.textHint;
        countdownText = tr.t('appointment_passed');
      } else if (days == 1) {
        countdownColor = AppColors.error;
        countdownText = tr.t('appointment_one_day_remaining');
      } else if (days <= 7) {
        countdownColor = AppColors.error;
        countdownText =
            tr.t('appointment_days_remaining').replaceAll('{n}', '$days');
      } else if (days <= 30) {
        countdownColor = AppColors.warning;
        countdownText =
            tr.t('appointment_days_remaining').replaceAll('{n}', '$days');
      } else {
        countdownColor = AppColors.success;
        countdownText =
            tr.t('appointment_days_remaining').replaceAll('{n}', '$days');
      }
    }

    final isCritical =
        daysUntil != null && daysUntil >= 0 && daysUntil <= 7;

    return GestureDetector(
      onTap: () => _pickDate(context, ref),
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Container(
          decoration: BoxDecoration(
            color: appointmentDate == null
                ? Theme.of(context).colorScheme.surfaceContainerLowest
                : countdownColor.withAlpha(15),
            borderRadius:
                const BorderRadius.all(Radius.circular(AppRadius.md)),
            border: Border.all(
              color: appointmentDate == null
                  ? Theme.of(context).colorScheme.outline
                  : countdownColor.withAlpha(77),
            ),
          ),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: countdownColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      countdownText,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: countdownColor,
                        fontWeight: isCritical
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    if (appointmentDate != null)
                      Text(
                        _formatDate(appointmentDate!),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (appointmentDate != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _clearDate(ref),
                  child: Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.sm),
                    child: Icon(Icons.close,
                        size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                )
              else
                Icon(Icons.add_circle_outline,
                    size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}

class _UrgencyBanner extends StatelessWidget {
  const _UrgencyBanner({
    required this.daysUntil,
    required this.unverifiedCount,
    required this.totalCount,
    required this.tr,
  });

  final int? daysUntil;
  final int unverifiedCount;
  final int totalCount;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    // Rule 1: All docs verified
    final cs = Theme.of(context).colorScheme;
    if (totalCount > 0 && unverifiedCount == 0) {
      return _BannerContainer(
        backgroundColor: AppColors.success.withAlpha(30),
        iconColor: AppColors.success,
        textColor: AppColors.success,
        icon: Icons.check_circle_rounded,
        label: tr.t('urgency_banner_ready'),
      );
    }

    final days = daysUntil;

    // Rule 2: Critical — appointment within 10 days with unverified docs
    if (days != null && days <= 10 && days >= 0 && unverifiedCount > 0) {
      return _BannerContainer(
        backgroundColor: cs.errorContainer,
        iconColor: cs.error,
        textColor: cs.onErrorContainer,
        icon: Icons.warning_amber_rounded,
        label: tr.t('urgency_banner_critical').replaceAll('{n}', unverifiedCount.toString()),
      );
    }

    // Rule 3: Warning — appointment 11–30 days away
    if (days != null && days > 10 && days <= 30) {
      return _BannerContainer(
        backgroundColor: AppColors.warning.withAlpha(26),
        iconColor: AppColors.warning,
        textColor: AppColors.warning,
        icon: Icons.access_time_rounded,
        label: tr.t('urgency_banner_warning').replaceAll('{n}', days.toString()),
      );
    }

    return const SizedBox.shrink();
  }
}

class _BannerContainer extends StatelessWidget {
  const _BannerContainer({
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
    required this.icon,
    required this.label,
  });

  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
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
      color: Theme.of(context).colorScheme.surface,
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
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text(
                '${(fraction * 100).round()}%',
                style: AppTextStyles.labelMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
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
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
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
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        boxShadow: const [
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
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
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
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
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
          color: Theme.of(context).colorScheme.secondaryContainer,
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
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.secondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              tr.t('document_status_pending_verification'),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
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
