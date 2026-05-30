import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';

class SchengenCountrySelectScreen extends ConsumerStatefulWidget {
  const SchengenCountrySelectScreen({super.key});

  @override
  ConsumerState<SchengenCountrySelectScreen> createState() =>
      _SchengenCountrySelectScreenState();
}

class _SchengenCountrySelectScreenState
    extends ConsumerState<SchengenCountrySelectScreen> {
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

  String _countryName(VisaRequirement req, String lang) {
    final raw = switch (lang) {
      'tr' => req.nameTr,
      'ar' => req.nameAr,
      _ => req.nameEn,
    };
    return raw.split(' — ').last;
  }

  @override
  Widget build(BuildContext context) {
    final tr = ref.watch(translationsProvider);
    final lang = ref.watch(languageProvider);

    final schengenCountries = visaRequirements
        .where((r) => r.visaTypeId.startsWith('schengen_'))
        .toList()
      ..sort(
        (a, b) => _countryName(a, lang).compareTo(_countryName(b, lang)),
      );

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('select_schengen_country')),
      ),
      body: ListView.separated(
        itemCount: schengenCountries.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final req = schengenCountries[index];
          final countryName = _countryName(req, lang);
          final isLoading = _loadingVisaTypeId == req.visaTypeId;

          final code = req.visaTypeId.substring('schengen_'.length);
          final flagEmoji = String.fromCharCodes(
            code.toUpperCase().codeUnits.map((c) => c - 0x41 + 0x1F1E6),
          );

          return ListTile(
            leading: Text(flagEmoji, style: const TextStyle(fontSize: 28)),
            title: Text(countryName, style: AppTextStyles.titleMedium),
            trailing: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
            onTap: isLoading
                ? null
                : () => _askForAppointmentAndCreate(req.visaTypeId),
          );
        },
      ),
    );
  }
}
