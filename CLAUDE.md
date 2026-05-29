# VisaGuide — Project Memory

## Ne Yapıyoruz
Kullanıcıların vize başvurularını hazırlamalarına yardımcı olan mobil uygulama.
- Vize türü seçimi (ABD, UK, Schengen)
- Kişiselleştirilmiş belge kontrol listesi + adım adım talimatlar
- AI ile belge fotoğrafı doğrulama (Claude Vision)

## Tech Stack
| Katman | Teknoloji |
|--------|-----------|
| Mobil | Flutter (Dart) — iOS & Android |
| State | Riverpod (flutter_riverpod ^2.6.1) |
| Navigation | GoRouter (^14.6.3) |
| Backend | Firebase (Auth, Firestore, Storage, Functions) |
| AI | Claude claude-sonnet-4-6 — sadece Firebase Function içinden çağrılır |
| i18n | TR / EN / AR (Arapça = RTL) |

## Proje Yapısı
```
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── theme/app_theme.dart        ← tasarım token'ları — renk/spacing buradan
│   └── router/app_router.dart      ← GoRouter — tüm rotalar buraya
├── features/
│   ├── auth/
│   │   ├── screens/                ← welcome, sign_in, sign_up
│   │   └── providers/auth_provider.dart
│   ├── home/
│   │   ├── screens/home_screen.dart
│   │   └── providers/home_provider.dart
│   ├── application/
│   │   ├── screens/                ← new_application, schengen_country_select,
│   │   │                              application_detail, document_detail
│   │   └── providers/application_provider.dart
│   └── verification/
│       └── screens/verification_result_screen.dart
├── shared/
│   ├── widgets/                    ← status_badge, language_picker (yeniden kullanılabilir)
│   └── providers/language_provider.dart
├── data/
│   ├── visa_requirements.dart      ← tüm vize + belge statik verisi
│   ├── doc_translations.dart       ← TR/AR belge içerik çevirileri
│   ├── models/                     ← Application, VisaType, DocumentRequirement,
│   │                                  DocumentSubmission, VerificationResult
│   └── repositories/               ← auth, application, document (Firebase buradan)
└── l10n/
    └── translations/               ← tr.dart, en.dart, ar.dart
```

## Desteklenen Vize Türleri
- `us_b1b2` — ABD Turist/İş
- `us_f1` — ABD Öğrenci
- `uk_visitor` — UK Standart Ziyaretçi
- `schengen_XX` — Her ülke ayrı (27 ülke, örn. schengen_de, schengen_fr)

## Demir Kurallar
1. Renk/spacing → `lib/core/theme/app_theme.dart` — asla hardcode yazma
2. Yeni rota → `lib/core/router/app_router.dart`
3. Yeni string → 3 locale dosyasına da ekle (tr/en/ar)
4. Anthropic API key → SADECE Firebase Function secrets'ta — app'te asla
5. Firebase → SADECE repository'ler üzerinden — ekranlar direkt çağıramaz
6. `const` constructor → her yerde mümkün olan yerde kullan
7. Navigation → `context.push()` / `context.go()` — Navigator.push kullanma

## AI Doğrulama Akışı
1. Kullanıcı fotoğraf çeker → Firebase Storage'a yüklenir
2. Firebase Function `verify-document` çağrılır
3. Function: görsel → base64 → Claude API → VerificationResult JSON
4. Sonuç Firestore'a kaydedilir, ekranda gösterilir

## Tamamlanan / Tamamlanacak
- [ ] Proje kurulumu (Flutter + Firebase init)
- [ ] Vize gereksinimleri araştırması (visa-research-agent)
- [ ] Auth ekranları
- [ ] Home ekranı
- [ ] Uygulama oluşturma + belge listesi
- [ ] AI doğrulama flow'u
- [ ] i18n (TR/EN/AR)
- [ ] App Store / Play Store hazırlığı
