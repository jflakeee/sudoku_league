/// Notification Service (P2-07)
///
/// Manages local push notifications for:
/// - Daily challenge reminders
/// - Mission expiry warnings
/// - Streak maintenance reminders
///
/// Uses flutter_local_notifications package.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize the notification service.
  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// Schedule a daily challenge reminder at a specific hour.
  Future<void> scheduleDailyChallengeReminder({int hour = 9}) async {
    await _cancelNotification(_dailyChallengeId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _dailyChallengeId,
      '오늘의 도전이 준비됐어요!',
      '새로운 일일 도전을 풀어보세요.',
      scheduled,
      _defaultDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule a streak reminder at a specific hour.
  Future<void> scheduleStreakReminder({int hour = 20}) async {
    await _cancelNotification(_streakReminderId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _streakReminderId,
      '연속 기록을 유지하세요!',
      '오늘 아직 게임을 하지 않았어요.',
      scheduled,
      _defaultDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule a mission expiry warning.
  Future<void> scheduleMissionExpiryWarning({
    required DateTime expiryTime,
    required String missionTitle,
  }) async {
    final warningTime = expiryTime.subtract(const Duration(hours: 3));
    if (warningTime.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      _missionExpiryId,
      '미션 만료 임박!',
      '$missionTitle 미션이 3시간 후 만료됩니다.',
      tz.TZDateTime.from(warningTime, tz.local),
      _defaultDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all scheduled notifications.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Cancel daily challenge reminder.
  Future<void> cancelDailyChallengeReminder() async {
    await _cancelNotification(_dailyChallengeId);
  }

  /// Cancel streak reminder.
  Future<void> cancelStreakReminder() async {
    await _cancelNotification(_streakReminderId);
  }

  /// Request notification permissions (iOS).
  Future<bool> requestPermission() async {
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }

    final iosPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  Future<void> _cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  // Notification IDs
  static const _dailyChallengeId = 1001;
  static const _streakReminderId = 1002;
  static const _missionExpiryId = 1003;

  // Default notification details
  static const _defaultDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'sudoku_league_channel',
      'Sudoku League',
      channelDescription: '스도쿠 리그 알림',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: DarwinNotificationDetails(),
  );
}
