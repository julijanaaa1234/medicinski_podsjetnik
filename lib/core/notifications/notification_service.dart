import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../storage/storage_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Channels
  static const String _alarmChannelId = 'medpods_alarm_ring';
  static const String _preChannelId = 'medpods_pre_30min';
  static const String _testChannelId = 'medpods_test';

  /* ================= INIT ================= */

  Future<void> init() async {
    debugPrint('NOTIF:init');

    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Sarajevo'));
    } catch (_) {}

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    try {
      await android?.requestExactAlarmsPermission();
    } catch (_) {}

    await _createChannels();
  }

  Future<void> _createChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        _alarmChannelId,
        'Alarm (zvuk)',
        importance: Importance.max,
        playSound: true,
      ),
    );

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        _preChannelId,
        'Podsjetnik',
        importance: Importance.high,
      ),
    );

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        _testChannelId,
        'Test notifikacije',
        importance: Importance.max,
      ),
    );
  }

  /* ================= TEST ================= */

  Future<void> showTestNow() async {
    final id = DateTime.now().millisecondsSinceEpoch & 0x7fffffff;

    await _plugin.show(
      id,
      'TEST notifikacija',
      'Ako vidiš ovo – notifikacije RADE ✅',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _testChannelId,
          'Test notifikacije',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );

    debugPrint('NOTIF: test shown');
  }

  NotificationDetails _alarmRingingDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'medpods_alarm_ring', // CHANNEL ID
        'Alarm (zvuk)',
        channelDescription: 'Alarm notifikacije sa zvukom',
        importance: Importance.max,
        priority: Priority.high,

        // 🔥 KLJUČNE STVARI
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true, // ⬅️ OVO tjera popup / alarm stil
        autoCancel: false,
        ongoing: true,

        playSound: true,
        enableVibration: true,

        sound: RawResourceAndroidNotificationSound('alarm'),
      ),
    );
  }

// ---------- DEBUG TEST (+5s) ----------
  Future<void> debugScheduleIn5Seconds() async {
    debugPrint('DEBUG: scheduling ALARM test in 5 seconds');

    final when = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));

    await _plugin.zonedSchedule(
      999999, // test ID
      'ALARM TEST ⏰',
      'Ako vidiš ovo kao popup – ALARM radi ✅',
      when,
      _alarmRingingDetails(), // ⬅️ OVDJE KORISTIMO ALARM DETAILS
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    debugPrint('DEBUG: ALARM test scheduled for $when');
  }

  /* ================= COMPAT API ================= */
  /// ⬇⬇⬇ OVO JE KLJUČNO ⬇⬇⬇
  /// ove metode postoje SAMO da app ne pukne

  Future<void> scheduleDaily({
    required String reminderId,
    required String title,
    required String body,
    required TimeOfDay time,
    required Map<String, String> payload,
  }) async {
    for (int wd = 1; wd <= 7; wd++) {
      await scheduleWeekly(
        reminderId: reminderId,
        title: title,
        body: body,
        time: time,
        weekdays: [wd],
        payload: payload,
      );
    }
  }

  Future<void> scheduleWeekly({
    required String reminderId,
    required String title,
    required String body,
    required TimeOfDay time,
    required List<int> weekdays,
    required Map<String, String> payload,
  }) async {
    for (final wd in weekdays) {
      final id = reminderId.hashCode + wd;
      final when = _nextWeekday(wd, time);

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _alarmChannelId,
            'Alarm',
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true,
          ),
        ),
        payload: jsonEncode(payload),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> rescheduleAllFromStorage(StorageService storage) async {
    debugPrint('NOTIF: rescheduleAllFromStorage');

    for (final r in storage.reminders) {
      if ((r['active'] ?? true) != true) continue;
      if (r['time'] == null || r['time'] == '') continue;

      final parts = r['time'].split(':');
      final time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );

      final weekdays = (r['weekdays'] as List?)?.cast<int>() ?? <int>[];

      await scheduleWeekly(
        reminderId: r['id'],
        title: 'Vrijeme za lijek',
        body: r['name'] ?? '',
        time: time,
        weekdays: weekdays.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : weekdays,
        payload: {'reminderId': r['id']},
      );
    }
  }

  /* ================= HELPERS ================= */

  tz.TZDateTime _nextWeekday(int weekday, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);

    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// DEBUG: zakazuje notifikaciju za 5 sekundi (bez weekly logike)

  Future<void> showPlainNow() async {
    debugPrint('TEST: showPlainNow()');

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _testChannelId,
        'Test notifikacije',
        channelDescription: 'Kanal za test notifikacije',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
    await _plugin.show(
        id, 'PLAIN TEST', 'Ako ovo ne vidiš -> OS blokira', details);
    debugPrint('TEST: showPlainNow() done');
  }
}
