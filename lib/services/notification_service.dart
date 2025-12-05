import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:trip/main.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  Future<void> init() async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    debugPrint('✅ Notification service initialized');
  }

  /// Schedule notification for today's total spending after 30 seconds
  Future<void> scheduleTodayTotalNotification() async {
    try {
      final double totalToday = transactionRepo.getTodayTotal();
      final scheduledTime =
          tz.TZDateTime.now(tz.local).add(const Duration(seconds: 30));

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'summary_channel_id',
        'Summary Notifications',
        channelDescription: 'Channel for spending summary',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(''),
      );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: DarwinNotificationDetails(),
      );

      final String formattedTotal = _formatCurrency(totalToday);

      await flutterLocalNotificationsPlugin.zonedSchedule(
        100,
        '📊 Ringkasan Pengeluaran Hari Ini',
        'Total pengeluaran Anda hari ini: $formattedTotal',
        scheduledTime,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      debugPrint(
          '✅ Today total notification scheduled in 30 seconds: $formattedTotal');
    } catch (e) {
      debugPrint('❌ Error scheduling today total notification: $e');
    }
  }

  /// Schedule daily reminder at 13:00 WIB
  Future<void> scheduleDailyReminder() async {
    try {
      final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledTime =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, 11, 0, 0);

      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'daily_reminder_channel_id',
        'Daily Reminders',
        channelDescription: 'Channel for daily reminders',
        importance: Importance.high,
        priority: Priority.high,
      );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: DarwinNotificationDetails(),
      );

      await flutterLocalNotificationsPlugin.zonedSchedule(
        200,
        '⏰ Pengingat Harian TripSaver',
        'Jangan lupa catat pengeluaran perjalanan Anda hari ini! 💸',
        scheduledTime,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents:
            DateTimeComponents.time, // Repeat daily at same time
      );

      debugPrint('✅ Daily reminder scheduled at 13:00 WIB: $scheduledTime');
    } catch (e) {
      debugPrint('❌ Error scheduling daily reminder: $e');
    }
  }

  Future<void> cancelDailyReminder() async {
    await flutterLocalNotificationsPlugin.cancel(200);
    debugPrint('🗑️ Daily reminder canceled');
  }

  /// Show instant notification for testing
  Future<void> showInstantNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'instant_channel_id',
      'Instant Notifications',
      channelDescription: 'Channel for instant notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(),
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      '🔔 Test Notifikasi',
      'Notifikasi test berhasil!',
      platformChannelSpecifics,
    );

    debugPrint('✅ Instant notification shown');
  }

  String _formatCurrency(double amount) {
    if (amount == 0) return 'Rp 0';

    if (amount >= 1000000) {
      return 'Rp ${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return 'Rp ${(amount / 1000).toStringAsFixed(0)}rb';
    } else {
      return 'Rp ${amount.toStringAsFixed(0)}';
    }
  }

  Future<void> checkPendingNotifications() async {
    final pendingNotifications =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    debugPrint('📋 Pending notifications: ${pendingNotifications.length}');
    for (var notification in pendingNotifications) {
      debugPrint('   - ID: ${notification.id}, Title: ${notification.title}');
    }
  }

  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    debugPrint('🗑️ All notifications canceled');
  }
}

