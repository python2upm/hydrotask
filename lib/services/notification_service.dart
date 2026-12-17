import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Callback wired from AppShell / HydroViewModel to handle real Android action taps
  void Function(String actionId)? onNotificationAction;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final actionId = response.actionId ?? '';
        if (actionId.isNotEmpty) {
          onNotificationAction?.call(actionId);
        }
      },
    );
    _initialized = true;
  }

  Future<bool> requestAndroidPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    await init();
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await androidImpl?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> showHydrationNotification({
    required String title,
    required String body,
    required String add250Label,
    required String add500Label,
    bool isCheckIn = false,
    bool vibrationOnly = false,
  }) async {
    if (kIsWeb) return;
    await init();

    final actions = <AndroidNotificationAction>[
      if (isCheckIn)
        const AndroidNotificationAction(
          'set_goal',
          'Set goal',
          showsUserInterface: true,
        ),
      AndroidNotificationAction(
        'add_250',
        add250Label,
        showsUserInterface: true,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        'add_500',
        add500Label,
        showsUserInterface: true,
        cancelNotification: true,
      ),
      if (!isCheckIn)
        const AndroidNotificationAction(
          'custom_drink',
          'Custom',
          showsUserInterface: true,
          cancelNotification: true,
        ),
    ];

    final androidDetails = AndroidNotificationDetails(
      vibrationOnly ? 'hydrotrack_vibe_channel' : 'hydrotrack_reminder_channel',
      vibrationOnly ? 'Hydration Reminders (Vibrate)' : 'Hydration Reminders',
      channelDescription: 'Scheduled water intake reminders from HydroTrack',
      importance: Importance.high,
      priority: Priority.high,
      playSound: !vibrationOnly,
      enableVibration: true,
      actions: actions,
    );

    await _plugin.show(
      id: isCheckIn ? 1001 : 1002,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
    );
  }
}
