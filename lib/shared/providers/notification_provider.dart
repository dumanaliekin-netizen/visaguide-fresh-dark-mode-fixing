import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visaguide/shared/services/notification_service.dart';

class NotificationsEnabledNotifier extends Notifier<bool> {
  static const _key = 'notifications_enabled';

  @override
  bool build() => true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? true;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
    if (!value) {
      await NotificationService.cancelAll();
    }
  }
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledNotifier, bool>(
  NotificationsEnabledNotifier.new,
);

class PassportExpiryNotifier extends Notifier<DateTime?> {
  static const _key = 'passport_expiry_ms';

  @override
  DateTime? build() => null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_key);
    if (ms != null) {
      state = DateTime.fromMillisecondsSinceEpoch(ms);
    }
  }

  Future<void> setDate(DateTime? date) async {
    state = date;
    final prefs = await SharedPreferences.getInstance();
    if (date == null) {
      await prefs.remove(_key);
      await NotificationService.cancelPassportReminders();
    } else {
      await prefs.setInt(_key, date.millisecondsSinceEpoch);
    }
  }
}

final passportExpiryProvider =
    NotifierProvider<PassportExpiryNotifier, DateTime?>(
  PassportExpiryNotifier.new,
);
