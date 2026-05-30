import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/core/router/app_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/features/home/providers/home_provider.dart';
import 'package:visaguide/shared/providers/notification_provider.dart';
import 'package:visaguide/shared/providers/theme_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';

class VisaGuideApp extends ConsumerWidget {
  const VisaGuideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    ref.listen(applicationsProvider, (_, next) {
      if (!ref.read(notificationsEnabledProvider)) return;
      next.whenData(NotificationService.scheduleDocumentReminders);
    });

    ref.listen(passportExpiryProvider, (_, expiry) {
      if (!ref.read(notificationsEnabledProvider)) return;
      if (expiry != null) {
        NotificationService.schedulePassportReminders(expiry);
      } else {
        NotificationService.cancelPassportReminders();
      }
    });

    return MaterialApp.router(
      title: 'VisaGuide',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
