---
description: Projeyi sıfırdan başlatmak için kullan. Flutter kurulumu, Firebase
  bağlantısı ve temel yapının oluşturulmasını yönetir.
---

Şu adımları sırayla gerçekleştir:

## Adım 1 — visa-research-agent ile araştırmayı başlat
visa-research-agent'ı kullanarak şu vize türleri için tüm belge gereksinimlerini araştır:
- US B1/B2 Tourist/Business
- US F-1 Student  
- UK Standard Visitor
- Schengen (Germany, France, Netherlands için tam liste; diğerleri için base liste)

Araştırma sonucunu `lib/data/visa_requirements.dart` dosyasına yaz.

## Adım 2 — Flutter projesini oluştur
```bash
flutter create visaguide --org com.visaguide --platforms ios,android
cd visaguide
```

## Adım 3 — pubspec.yaml bağımlılıklarını ekle
```yaml
dependencies:
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  go_router: ^14.6.3
  firebase_core: ^3.13.1
  firebase_auth: ^5.5.2
  cloud_firestore: ^5.6.6
  firebase_storage: ^12.4.5
  image_picker: ^1.1.2
  shared_preferences: ^2.3.4
  http: ^1.2.2
  uuid: ^4.5.1

dev_dependencies:
  riverpod_generator: ^2.6.1
  build_runner: ^2.4.13
  flutter_lints: ^5.0.0
```

## Adım 4 — Temel yapıyı oluştur
firebase-agent ile:
- Firestore koleksiyon yapısını kur
- `firestore.rules` ve `storage.rules` dosyalarını oluştur
- Cloud Function iskeletini oluştur (`functions/src/verifyDocument.ts`)

flutter-ui-agent ile:
- `lib/core/theme/app_theme.dart` oluştur
- `lib/core/router/app_router.dart` oluştur

## Adım 5 — Auth flow
Paralel olarak:
- flutter-ui-agent: welcome, sign_in, sign_up ekranları
- state-agent: auth_provider ve auth_repository
- i18n-agent: tüm auth string'leri TR/EN/AR

## Adım 6 — qa-agent ile kontrol
Her adım sonrası qa-agent çalıştır.
