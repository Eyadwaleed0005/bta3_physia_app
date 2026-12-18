import 'package:bta3_physia/features/notifications/data/local/flutter_local_notification_data_source.dart';
import 'package:bta3_physia/features/notifications/data/models/app_notification_model.dart';
import 'package:bta3_physia/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseNotificationBackgroundHandler(
  RemoteMessage message,
) async {
  if (kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      message.notification != null) {
    return;
  }

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  final notification = AppNotificationModel.fromRemoteMessage(message);

  if (notification.title.isEmpty && notification.body.isEmpty) {
    return;
  }

  final localDataSource = FlutterLocalNotificationDataSource(
    localNotificationsPlugin: FlutterLocalNotificationsPlugin(),
  );

  await localDataSource.initialize(requestPermission: false);
  await localDataSource.showNotification(notification: notification);
}
