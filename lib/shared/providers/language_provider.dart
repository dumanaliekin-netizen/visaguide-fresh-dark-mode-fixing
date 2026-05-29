import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visaguide/l10n/translations/translations.dart';

const _kLanguageKey = 'selected_language';

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => 'tr'; // default Turkish

  Future<void> setLanguage(String langCode) async {
    state = langCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageKey, langCode);
  }

  Future<void> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLanguageKey);
    if (saved != null) state = saved;
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, String>(LanguageNotifier.new);

final translationsProvider = Provider<Map<String, String>>((ref) {
  final lang = ref.watch(languageProvider);
  return switch (lang) {
    'en' => translationsEn,
    'ar' => translationsAr,
    _ => translationsTr,
  };
});

extension TranslateX on Map<String, String> {
  String t(String key) => this[key] ?? key;
}
