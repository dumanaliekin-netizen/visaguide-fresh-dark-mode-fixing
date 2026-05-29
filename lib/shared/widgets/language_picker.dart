import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.flag,
    required this.nameKey,
  });

  final String code;
  final String flag;
  final String nameKey;
}

const _kLanguageOptions = [
  _LanguageOption(code: 'tr', flag: '🇹🇷', nameKey: 'lang_tr'),
  _LanguageOption(code: 'en', flag: '🇬🇧', nameKey: 'lang_en'),
  _LanguageOption(code: 'ar', flag: '🇸🇦', nameKey: 'lang_ar'),
];

class LanguagePickerWidget extends ConsumerWidget {
  const LanguagePickerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);
    final translations = ref.watch(translationsProvider);

    final current = _kLanguageOptions.firstWhere(
      (o) => o.code == currentLang,
      orElse: () => _kLanguageOptions.first,
    );

    return PopupMenuButton<String>(
      tooltip: translations.t('language'),
      onSelected: (langCode) {
        ref.read(languageProvider.notifier).setLanguage(langCode);
      },
      itemBuilder: (context) => _kLanguageOptions
          .map(
            (option) => PopupMenuItem<String>(
              value: option.code,
              child: Row(
                children: [
                  Text(
                    option.flag,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    translations.t(option.nameKey),
                    style: TextStyle(
                      fontWeight: option.code == currentLang
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  if (option.code == currentLang) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check, size: 16),
                  ],
                ],
              ),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              current.flag,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 4),
            Text(
              translations.t(current.nameKey),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}
