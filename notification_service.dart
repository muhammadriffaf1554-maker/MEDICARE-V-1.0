import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/medication_schedule.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _channelId = 'medicare_alarm_v2';
  static const String _channelName = 'Pengingat Minum Obat MEDICARE';
  static const String _channelDesc = 'Notifikasi alarm jadwal minum obat harian sesuai standar ISO';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
      await androidImpl.requestExactAlarmsPermission();
    }
    _initialized = true;
  }

  NotificationDetails _details() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
    );
    return const NotificationDetails(android: androidDetails);
  }

  Future<void> syncAllSchedules(List<MedicationSchedule> schedules, bool enabled) async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
    if (!enabled) return;

    int notifId = 1000;
    for (final med in schedules) {
      if (!med.isActive) continue;
      for (final timeStr in med.times) {
        final parts = timeStr.split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]) ?? 8;
        final minute = int.tryParse(parts[1]) ?? 0;

        final now = tz.TZDateTime.now(tz.local);
        var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }

        try {
          await _plugin.zonedSchedule(
            notifId++,
            'Waktunya Minum ${med.name}',
            '${med.doseSummary} • Jadwal pukul $timeStr',
            scheduled,
            _details(),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        } catch (_) {
          await _plugin.zonedSchedule(
            notifId++,
            'Waktunya Minum ${med.name}',
            '${med.doseSummary} • Jadwal pukul $timeStr',
            scheduled,
            _details(),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        }
      }
    }
  }

  Future<void> scheduleSnooze15Min(MedicationSchedule med) async {
    if (kIsWeb) return;
    await init();
    final snoozeTime = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 15));
    await _plugin.zonedSchedule(
      9999,
      'Pengingat Ulang: ${med.name}',
      'Ditunda 15 menit lalu • ${med.doseSummary}',
      snoozeTime,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showTestAlarm() async {
    if (kIsWeb) return;
    await init();
    await _plugin.show(
      8888,
      'Uji Pengingat Obat MEDICARE',
      'Alarm Android aktif! Notifikasi obat Anda akan berbunyi tepat waktu.',
      _details(),
    );
  }
}
