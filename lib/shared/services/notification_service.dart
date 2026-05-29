import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:visaguide/data/models/application.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const int _passportId6Mo = 1;
  static const int _passportId3Mo = 2;
  static const int _passportId1Mo = 3;
  static const int _docBaseId = 100;
  static const int _docSlotsPerApp = 4;

  static const _iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: false,
    presentSound: true,
  );
  static const _androidDetails = AndroidNotificationDetails(
    'visaguide_reminders',
    'VisaGuide Reminders',
    channelDescription: 'Reminders for visa applications and passport expiry',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );
  static const _details = NotificationDetails(
    iOS: _iosDetails,
    android: _androidDetails,
  );

  static Future<void> initialize() async {
    tz_data.initializeTimeZones();
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(iOS: iosInit, android: androidInit);
    await _plugin.initialize(initSettings);
  }

  static Future<bool> requestPermissions() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: false, sound: true) ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return false;
  }

  static Future<void> schedulePassportReminders(DateTime expiryDate) async {
    await cancelPassportReminders();
    final now = DateTime.now();
    final reminders = [
      (
        id: _passportId6Mo,
        date: expiryDate.subtract(const Duration(days: 183)),
        title: 'Passport Expiry Reminder',
        body: 'Your passport is expiring in 6 months.',
      ),
      (
        id: _passportId3Mo,
        date: expiryDate.subtract(const Duration(days: 90)),
        title: 'Passport Expiry Reminder',
        body: 'Your passport is expiring in 3 months.',
      ),
      (
        id: _passportId1Mo,
        date: expiryDate.subtract(const Duration(days: 30)),
        title: 'Urgent: Passport Expiry',
        body: 'Your passport is expiring in 1 month.',
      ),
    ];
    for (final r in reminders) {
      if (r.date.isAfter(now)) {
        await _plugin.zonedSchedule(
          r.id,
          r.title,
          r.body,
          tz.TZDateTime.from(r.date, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'passport',
        );
      }
    }
  }

  static Future<void> cancelPassportReminders() async {
    await _plugin.cancel(_passportId6Mo);
    await _plugin.cancel(_passportId3Mo);
    await _plugin.cancel(_passportId1Mo);
  }

  static Future<void> scheduleDocumentReminders(List<Application> apps) async {
    await cancelDocumentReminders();
    final now = DateTime.now();
    // Schedule at 10:00 AM after 1, 3, 7, and 14 days
    const delays = [1, 3, 7, 14];
    int appIndex = 0;

    for (final app in apps.take(10)) {
      final missingCount = app.documentChecklist.values.where((v) => !v).length;
      if (missingCount == 0) {
        continue;
      }
      final visaName = _visaName(app.visaTypeId);
      final body = missingCount == 1
          ? 'Only 1 document is missing until you complete your $visaName application!'
          : '$missingCount documents are still missing for your $visaName application';

      for (int i = 0; i < delays.length; i++) {
        final scheduledDate = DateTime(now.year, now.month, now.day, 10, 0)
            .add(Duration(days: delays[i]));
        final id = _docBaseId + appIndex * _docSlotsPerApp + i;
        await _plugin.zonedSchedule(
          id,
          'VisaGuide Reminder',
          body,
          tz.TZDateTime.from(scheduledDate, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'documents:${app.id}',
        );
      }
      appIndex++;
    }
  }

  static Future<void> cancelDocumentReminders() async {
    for (int i = 0; i < 10 * _docSlotsPerApp; i++) {
      await _plugin.cancel(_docBaseId + i);
    }
  }

  static Future<void> scheduleAppointmentReminders(
    String applicationId,
    DateTime appointmentDate,
    int missingDocsCount,
  ) async {
    await cancelAppointmentReminders(applicationId);
    final now = DateTime.now();
    final base = _appointmentBaseId(applicationId);
    final reminders = [
      (
        id: base + 0,
        date: appointmentDate.subtract(const Duration(days: 30)),
        title: 'VisaGuide Appointment',
        body: 'Your appointment is in 1 month. Start preparing your documents now.',
      ),
      (
        id: base + 1,
        date: appointmentDate.subtract(const Duration(days: 14)),
        title: 'VisaGuide Appointment',
        body: missingDocsCount == 1
            ? '1 document still missing. Your appointment is in 14 days.'
            : '$missingDocsCount document(s) still missing. Your appointment is in 14 days.',
      ),
      (
        id: base + 2,
        date: appointmentDate.subtract(const Duration(days: 7)),
        title: 'VisaGuide Appointment',
        body: '1 week until your appointment — final check!',
      ),
      (
        id: base + 3,
        date: appointmentDate.subtract(const Duration(days: 1)),
        title: 'VisaGuide Appointment',
        body: 'Your appointment is tomorrow. Are all your documents ready?',
      ),
    ];
    for (final reminder in reminders) {
      if (reminder.date.isAfter(now)) {
        await _plugin.zonedSchedule(
          reminder.id,
          reminder.title,
          reminder.body,
          tz.TZDateTime.from(reminder.date, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'appointment:$applicationId',
        );
      }
    }
  }

  static Future<void> cancelAppointmentReminders(String applicationId) async {
    final base = _appointmentBaseId(applicationId);
    for (int i = 0; i < 4; i++) {
      await _plugin.cancel(base + i);
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  static String _visaName(String visaTypeId) {
    switch (visaTypeId) {
      case 'us_b1b2':
        return 'US B1/B2';
      case 'us_f1':
        return 'US F-1';
      case 'uk_visitor':
        return 'UK Visitor';
      default:
        if (visaTypeId.startsWith('schengen_')) {
          final country = visaTypeId.split('_').last.toUpperCase();
          return 'Schengen ($country)';
        }
        return 'Visa';
    }
  }

  static int _appointmentBaseId(String appId) =>
      10000 + (appId.hashCode.abs() % 90000) * 4;
}
