import 'dart:async';

import 'package:bta3_physia/core/style/app_color.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/app_notification_model.dart';
import 'local_notification_data_source.dart';

class FlutterLocalNotificationDataSource
    implements LocalNotificationDataSource {
  FlutterLocalNotificationDataSource({
    required FlutterLocalNotificationsPlugin localNotificationsPlugin,
  }) : _localNotificationsPlugin = localNotificationsPlugin;

  final FlutterLocalNotificationsPlugin _localNotificationsPlugin;
  final _openedNotificationsController =
      StreamController<AppNotificationModel>.broadcast();

  static const String channelId = 'high_importance_channel_v2';
  static const String _channelName = 'إشعارات بتاع فيزيا';
  static const String _channelDescription =
      'إشعارات الكورسات والامتحانات والبث المباشر';
  static const String _notificationIcon = 'ic_notification';

  static const _androidChannel = AndroidNotificationChannel(
    channelId,
    _channelName,
    description: _channelDescription,
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  @override
  Future<void> initialize({bool requestPermission = true}) async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings(_notificationIcon),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotificationsPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );

    final androidPlugin = _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(_androidChannel);

    if (requestPermission) {
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  @override
  Future<void> showNotification({required AppNotificationModel notification}) {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDescription,
        color: ColorPalette.primary,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        onlyAlertOnce: true,
        styleInformation: BigTextStyleInformation(
          notification.body,
          contentTitle: notification.title,
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    return _localNotificationsPlugin.show(
      id: notification.eventId.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: notification.toPayload(),
    );
  }

  @override
  Stream<AppNotificationModel> streamOpenedNotifications() {
    return _openedNotificationsController.stream;
  }

  @override
  Future<AppNotificationModel?> getInitialNotification() async {
    final launchDetails = await _localNotificationsPlugin
        .getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;

    if (launchDetails?.didNotificationLaunchApp != true ||
        payload == null ||
        payload.trim().isEmpty) {
      return null;
    }

    return AppNotificationModel.fromPayload(payload);
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.trim().isEmpty) return;

    try {
      _openedNotificationsController.add(
        AppNotificationModel.fromPayload(payload),
      );
    } catch (error, stackTrace) {
      _openedNotificationsController.addError(error, stackTrace);
    }
  }
}
