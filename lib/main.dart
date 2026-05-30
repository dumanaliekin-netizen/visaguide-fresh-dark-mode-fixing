import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/app.dart';
import 'package:visaguide/firebase_options.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/providers/notification_provider.dart';
import 'package:visaguide/shared/providers/theme_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.initialize();

  final container = ProviderContainer();
  await container.read(languageProvider.notifier).loadSaved();
  await container.read(themeModeProvider.notifier).loadSaved();
  await container.read(notificationsEnabledProvider.notifier).load();
  await container.read(passportExpiryProvider.notifier).load();

  runApp(UncontrolledProviderScope(container: container, child: const VisaGuideApp()));
}
