import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';

class NewApplicationScreen extends ConsumerStatefulWidget {
  const NewApplicationScreen({super.key});

  @override
  ConsumerState<NewApplicationScreen> createState() =>
      _NewApplicationScreenState();
}

class _NewApplicationScreenState extends ConsumerState<NewApplicationScreen> {
  String? _loadingVisaTypeId;

  Future<void> _createApplication(
    String visaTypeId, {
    DateTime? appointmentDate,
  }) async {
    if (_loadingVisaTypeId != null) return;
    setState(() => _loadingVisaTypeId = visaTypeId);
    try {
      final app = await ref
          .read(applicationCreatorProvider.notifier)
          .create(visaTypeId, appointmentDate: appointmentDate);
      if (appointmentDate != null && app.documentChecklist.isNotEmpty) {
        final missingCount =
            app.documentChecklist.values.where((v) => !v).length;
        NotificationService.scheduleAppointmentReminders(
          app.id,
          appointmentDate,
          missingCount,
        );
      }
      if (mounted) {
        context.push('/application/${app.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingVisaTypeId = null);
    }
  }

  Future<void> _askForAppointmentAndCreate(String visaTypeId) async {
    final tr = ref.read(translationsProvider);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(sheetContext).colorScheme.outlineVariant,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(AppRadius.full)),
                ),
              ),
              Text(
                tr.t('appointment_do_you_have_date'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.all(Radius.circular(AppRadius.md)),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 365 * 3)),
                    );
                    if (picked != null) {
                      await _createApplication(
                        visaTypeId,
                        appointmentDate: picked,
                      );
                    }
                  },
                  child: Text(tr.t('appointment_yes_i_have')),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    side: BorderSide(color: Theme.of(sheetContext).colorScheme.outline),
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.all(Radius.circular(AppRadius.md)),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _createApplication(visaTypeId);
                  },
                  child: Text(tr.t('appointment_skip_for_now')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = ref.watch(translationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('select_visa_type')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _SectionHeader(
            flagAsset: 'assets/images/flag_us.png',
            label: tr.t('section_us'),
          ),
          _VisaTypeCard(
            title: tr.t('visa_us_b1b2'),
            subtitle: tr.t('visa_us_b1b2_subtitle'),
            flagAsset: 'assets/images/flag_us.png',
            isLoading: _loadingVisaTypeId == 'us_b1b2',
            onTap: () => _askForAppointmentAndCreate('us_b1b2'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _VisaTypeCard(
            title: tr.t('visa_us_f1'),
            subtitle: tr.t('visa_us_f1_subtitle'),
            flagAsset: 'assets/images/flag_us.png',
            isLoading: _loadingVisaTypeId == 'us_f1',
            onTap: () => _askForAppointmentAndCreate('us_f1'),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(
            flagAsset: 'assets/images/flag_uk.png',
            label: tr.t('section_uk'),
          ),
          _VisaTypeCard(
            title: tr.t('visa_uk_visitor'),
            subtitle: tr.t('visa_uk_visitor_subtitle'),
            flagAsset: 'assets/images/flag_uk.png',
            isLoading: _loadingVisaTypeId == 'uk_visitor',
            onTap: () => _askForAppointmentAndCreate('uk_visitor'),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(
            flagAsset: 'assets/images/flag_eu.png',
            label: tr.t('section_schengen'),
          ),
          _VisaTypeCard(
            title: tr.t('visa_schengen'),
            subtitle: tr.t('visa_schengen_subtitle'),
            flagAsset: 'assets/images/flag_eu.png',
            isLoading: false,
            onTap: () => context.push('/schengen-select'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.flagAsset, required this.label});

  final String flagAsset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.xs),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            child: Image.asset(
              flagAsset,
              width: 22,
              height: 15,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisaTypeCard extends StatelessWidget {
  const _VisaTypeCard({
    required this.title,
    required this.subtitle,
    required this.flagAsset,
    required this.isLoading,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String flagAsset;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: isLoading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.all(Radius.circular(AppRadius.sm)),
                child: Image.asset(
                  flagAsset,
                  width: 56,
                  height: 38,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
