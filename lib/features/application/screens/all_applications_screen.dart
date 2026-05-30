import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/application.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/features/home/providers/home_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class AllApplicationsScreen extends ConsumerWidget {
  const AllApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final applicationsAsync = ref.watch(applicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('all_applications_title')),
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
            : _ApplicationList(applications: applications, tr: tr),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/application/new'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        icon: const Icon(Icons.add),
        label: Text(tr.t('new_application')),
      ),
    );
  }
}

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
                Icons.description_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              tr.t('home_no_applications'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              tr.t('home_start_new'),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _ApplicationList extends StatelessWidget {
  const _ApplicationList({
    required this.applications,
    required this.tr,
  });

  final List<Application> applications;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: applications.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) =>
          _ApplicationCard(application: applications[index], tr: tr),
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  const _ApplicationCard({
    required this.application,
    required this.tr,
  });

  final Application application;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final checklist = application.documentChecklist;
    final total = checklist.length;
    final completed = checklist.values.where((v) => v).length;
    final progress = total > 0 ? completed / total : 0.0;
    final pct = (progress * 100).round();

    return Card(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push('/application/${application.id}'),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _flagEmoji(application.visaTypeId),
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _visaLabel(application.visaTypeId, tr, lang),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(application.updatedAt),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(status: application.status, tr: tr),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    onSelected: (value) {
                      if (value == 'delete') _confirmDelete(context, ref, tr);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              tr.t('delete_application'),
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (total > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr.t('overall_progress'),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.full),
                  ),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$completed / $total',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Map<String, String> tr) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr.t('delete_application')),
        content: Text(tr.t('delete_application_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr.t('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await ref
                    .read(applicationDeleterProvider.notifier)
                    .delete(application.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr.t('application_deleted'))),
                  );
                }
              } catch (_) {}
            },
            child: Text(
              tr.t('delete'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  String _flagEmoji(String visaTypeId) {
    if (visaTypeId.startsWith('us_')) return '\u{1F1FA}\u{1F1F8}';
    if (visaTypeId == 'uk_visitor') return '\u{1F1EC}\u{1F1E7}';
    if (visaTypeId.startsWith('schengen_')) {
      final code = visaTypeId.substring('schengen_'.length);
      return countryFlagEmoji(code);
    }
    return '\u{1F30D}';
  }

  String _visaLabel(String visaTypeId, Map<String, String> tr, String lang) {
    if (visaTypeId.startsWith('schengen_')) return visaDisplayName(visaTypeId, lang);
    return tr.t('visa_$visaTypeId');
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.tr});

  final ApplicationStatus status;
  final Map<String, String> tr;

  Color _color(BuildContext context) => switch (status) {
        ApplicationStatus.draft => Theme.of(context).colorScheme.onSurfaceVariant,
        ApplicationStatus.inProgress => AppColors.warning,
        ApplicationStatus.submitted => Theme.of(context).colorScheme.primary,
        ApplicationStatus.approved => AppColors.success,
        ApplicationStatus.rejected => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.full)),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        _label(tr),
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _label(Map<String, String> tr) => switch (status) {
        ApplicationStatus.draft => tr.t('status_draft'),
        ApplicationStatus.inProgress => tr.t('status_in_progress'),
        ApplicationStatus.submitted => tr.t('status_submitted'),
        ApplicationStatus.approved => tr.t('status_approved'),
        ApplicationStatus.rejected => tr.t('document_status_rejected'),
      };
}
