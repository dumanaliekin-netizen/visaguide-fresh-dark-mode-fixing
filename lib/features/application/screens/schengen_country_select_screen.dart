import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class SchengenCountrySelectScreen extends ConsumerStatefulWidget {
  const SchengenCountrySelectScreen({super.key});

  @override
  ConsumerState<SchengenCountrySelectScreen> createState() =>
      _SchengenCountrySelectScreenState();
}

class _SchengenCountrySelectScreenState
    extends ConsumerState<SchengenCountrySelectScreen> {
  String? _loadingVisaTypeId;

  Future<void> _createApplication(String visaTypeId) async {
    if (_loadingVisaTypeId != null) return;
    setState(() => _loadingVisaTypeId = visaTypeId);
    try {
      final app = await ref
          .read(applicationCreatorProvider.notifier)
          .create(visaTypeId);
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
      backgroundColor: AppColors.background,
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
                : const Icon(Icons.chevron_right, color: AppColors.textHint),
            onTap: isLoading ? null : () => _createApplication(req.visaTypeId),
          );
        },
      ),
    );
  }
}
