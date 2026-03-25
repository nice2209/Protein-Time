import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static const _intakeChannelId = 'pt_intake';
  static const _intakeChannelName = '섭취 알림';
  static const _intakeChannelDesc = '프로틴 섭취 시간 알림';
  static const _intakeBaseId = 100; // 100~105 (최대 6회)

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ── 초기화 ───────────────────────────────────────────────
  Future<void> initialize() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();
    // 한국 시간대 설정
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);
  }

  // ── 권한 요청 ────────────────────────────────────────────
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final iOS = _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (iOS != null) {
      final granted = await iOS.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  // ── 섭취 알림 예약 ───────────────────────────────────────
  Future<void> scheduleIntakeNotifications(int dailyCount) async {
    if (kIsWeb) return;

    await cancelIntakeNotifications();

    final times = getScheduledTimePairs(dailyCount);

    for (int i = 0; i < times.length; i++) {
      final (hour, minute) = times[i];
      final scheduledDate = _nextInstanceOfTime(hour, minute);

      await _plugin.zonedSchedule(
        _intakeBaseId + i,
        '프로틴 섭취 시간',
        '오늘 ${i + 1}번째 프로틴 섭취 시간입니다. 잊지 마세요!',
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _intakeChannelId,
            _intakeChannelName,
            channelDescription: _intakeChannelDesc,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFFFF6B2B),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  // ── 알림 취소 ────────────────────────────────────────────
  Future<void> cancelIntakeNotifications() async {
    if (kIsWeb) return;
    for (int i = 0; i < 6; i++) {
      await _plugin.cancel(_intakeBaseId + i);
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  // ── 다음 알림 시간 계산 ──────────────────────────────────
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ── 예약 시간 목록 (화면 표시용) ─────────────────────────
  /// (hour, minute) 쌍 목록 반환
  List<(int, int)> getScheduledTimePairs(int dailyCount) {
    const startHour = 7;
    const endHour = 22;
    final intervalMinutes =
        ((endHour - startHour) * 60 / dailyCount).round();

    return List.generate(dailyCount, (i) {
      final totalMinutes = startHour * 60 + i * intervalMinutes;
      return (totalMinutes ~/ 60, totalMinutes % 60);
    });
  }

  // ── 테스트 알림 (5초 후) ─────────────────────────────────
  Future<void> sendTestNotification() async {
    if (kIsWeb) return;

    final scheduledDate = tz.TZDateTime.now(tz.local).add(
      const Duration(seconds: 5),
    );

    await _plugin.zonedSchedule(
      999,
      '프로틴 섭취 시간',
      '테스트 알림입니다. 알림이 정상 동작하고 있습니다!',
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _intakeChannelId,
          _intakeChannelName,
          channelDescription: _intakeChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFFFF6B2B),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// 화면에 표시할 문자열 목록 (예: ['오전 7:00', '오후 1:30'])
  List<String> getScheduledTimeLabels(int dailyCount) {
    return getScheduledTimePairs(dailyCount).map((pair) {
      final (hour, minute) = pair;
      final period = hour < 12 ? '오전' : '오후';
      final displayHour = hour == 0
          ? 12
          : hour > 12
              ? hour - 12
              : hour;
      return '$period $displayHour:${minute.toString().padLeft(2, '0')}';
    }).toList();
  }
}

