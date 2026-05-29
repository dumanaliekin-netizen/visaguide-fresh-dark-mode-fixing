import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class NewApplicationScreen extends ConsumerStatefulWidget {
  const NewApplicationScreen({super.key});

  @override
  ConsumerState<NewApplicationScreen> createState() =>
      _NewApplicationScreenState();
}

class _NewApplicationScreenState extends ConsumerState<NewApplicationScreen> {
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

  @override
  Widget build(BuildContext context) {
    final tr = ref.watch(translationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr.t('select_visa_type')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _SectionHeader(
            flagAsset: 'assets/images/flag_us.png',
            label: 'United States',
          ),
          _VisaTypeCard(
            title: tr.t('visa_us_b1b2'),
            subtitle: tr.t('visa_us_b1b2_subtitle'),
            flagAsset: 'assets/images/flag_us.png',
            isLoading: _loadingVisaTypeId == 'us_b1b2',
            onTap: () => _createApplication('us_b1b2'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _VisaTypeCard(
            title: tr.t('visa_us_f1'),
            subtitle: tr.t('visa_us_f1_subtitle'),
            flagAsset: 'assets/images/flag_us.png',
            isLoading: _loadingVisaTypeId == 'us_f1',
            onTap: () => _createApplication('us_f1'),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(
            flagAsset: 'assets/images/flag_uk.png',
            label: 'United Kingdom',
          ),
          _VisaTypeCard(
            title: tr.t('visa_uk_visitor'),
            subtitle: tr.t('visa_uk_visitor_subtitle'),
            flagAsset: 'assets/images/flag_uk.png',
            isLoading: _loadingVisaTypeId == 'uk_visitor',
            onTap: () => _createApplication('uk_visitor'),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(
            flagAsset: 'assets/images/flag_eu.png',
            label: 'Schengen Area',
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
              color: AppColors.textSecondary,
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
                borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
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
                const Icon(Icons.chevron_right, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}
