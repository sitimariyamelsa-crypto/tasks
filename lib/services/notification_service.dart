import 'dart:developer'; // Untuk log
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart'; // Import ini
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notif =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // 1. Init Timezone Database
    tz.initializeTimeZones();

    // 2. 🔥 DETEKSI & BERSIHKAN NAMA TIMEZONE
    String timeZoneName;
    try {
      // Ambil raw string dari library
      final timezone = await FlutterTimezone.getLocalTimezone();
      final String rawTimezone = timezone.toString();
      log('Raw Timezone: $rawTimezone'); // Debugging

      if (rawTimezone.startsWith('TimezoneInfo')) {
        // Ambil teks di antara tanda kurung '(' dan koma ','
        final parts = rawTimezone.split('(');
        if (parts.length > 1) {
          final cleanPart = parts[1].split(',');
          timeZoneName = cleanPart[0].trim();
        } else {
          timeZoneName = rawTimezone;
        }
      } else {
        timeZoneName = rawTimezone;
      }
    } catch (e) {
      log('❌ Gagal ambil timezone, pakai default Jakarta');
      timeZoneName = 'Asia/Jakarta';
    }

    // 3. SET LOKASI DENGAN FALLBACK AMAN
    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      log('✅ Sukses set lokasi ke: $timeZoneName');
      log('🌍 Configured Local Timezone: ${tz.local.name}');
    } catch (e) {
      log('⚠️ Gagal set lokasi "$timeZoneName", fallback ke Asia/Jakarta');
      // Jika string hasil parsing masih salah, paksa ke Jakarta agar tidak Crash
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

    // 4. Init Notifikasi Android
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _notif.initialize(initSettings);

    final platform = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await platform?.requestNotificationsPermission();
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'pomodoro_channel', // ID Channel khusus Pomodoro
      'Pomodoro Timer',
      channelDescription: 'Notifikasi saat sesi fokus selesai',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const details = NotificationDetails(android: androidDetails);

    // Kita gunakan ID 999 agar tidak bentrok dengan ID tugas (task) lainnya
    await _notif.show(999, title, body, details);
  }

  static Future<void> scheduleTaskNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // Kurangi 10 menit
    var notifyTime = scheduledDate.subtract(const Duration(minutes: 10));

    // 🔍 Debug Log: Cek waktu di console
    log('Target Task: $scheduledDate');
    log('Jadwal Notif (Awal): $notifyTime');
    log('Waktu Sekarang: ${DateTime.now()}');

    // Cek apakah waktu sudah lewat
    if (notifyTime.isBefore(DateTime.now())) {
      log('⚠️ Waktu H-10 menit sudah lewat, mencoba jadwal sesuai waktu task...');
      notifyTime = scheduledDate;
    }

    if (notifyTime.isBefore(DateTime.now())) {
      log('❌ GAGAL: Waktu notifikasi sudah lewat dari sekarang.');
      return;
    }

    // 🔥 CEK PERMISSION EXACT ALARM (Android 12+)
    final androidPlatform = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlatform != null) {
      final bool? granted = await androidPlatform.requestExactAlarmsPermission();
      log('🔔 Exact Alarm Permission Status: $granted');
      
      // Jika null (bukan Android 12+) atau true, lanjut.
      // Jika false, kita tidak bisa garansi waktu tepat, tapi tetap coba schedule.
    }

    // Konversi ke TZDateTime
    final scheduledTv = tz.TZDateTime.from(notifyTime, tz.local);

    log('🕒 Scheduling Notification at (TZ): $scheduledTv');

    await _notif.zonedSchedule(
      id,
      '⏰ Reminder Task',
      '$title\n$body',
      scheduledTv,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel_new', // Channel ID BARU
          'Task Reminder',
          importance: Importance.max,
          priority: Priority.high,
          channelDescription: 'Notifikasi untuk pengingat tugas',
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    log('✅ SUKSES: Notifikasi dijadwalkan untuk ID $id');
    
    // Debug: Cek apakah benar-benar ada di antrian
    final pending = await _notif.pendingNotificationRequests();
    log('📋 Jumlah Pending Notifikasi: ${pending.length}');
    for (var p in pending) {
      log('   - ID: ${p.id}, Title: ${p.title}, Body: ${p.body}');
    }
  }

  static Future<void> cancel(int id) async {
    await _notif.cancel(id);
  }
}
