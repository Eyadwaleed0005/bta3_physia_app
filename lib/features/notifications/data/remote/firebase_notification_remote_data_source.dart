import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/app_notification_model.dart';
import 'notification_remote_data_source.dart';

class FirebaseNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  const FirebaseNotificationRemoteDataSource({
    required FirebaseMessaging firebaseMessaging,
  }) : _firebaseMessaging = firebaseMessaging;

  final FirebaseMessaging _firebaseMessaging;

  static const String _gradeTopicPrefix = 'grade_';
  static final RegExp _validGradeId = RegExp(r'^[a-zA-Z0-9_.~%-]+$');

  @override
  Future<void> requestPermission() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
  }

  @override
  Future<void> subscribeToGradeTopic({required String gradeId}) {
    return _firebaseMessaging.subscribeToTopic(_createGradeTopic(gradeId));
  }

  @override
  Future<void> unsubscribeFromGradeTopic({required String gradeId}) {
    return _firebaseMessaging.unsubscribeFromTopic(_createGradeTopic(gradeId));
  }

  @override
  Stream<AppNotificationModel> streamForegroundNotifications() {
    return FirebaseMessaging.onMessage.map(
      AppNotificationModel.fromRemoteMessage,
    );
  }

  @override
  Stream<AppNotificationModel> streamOpenedNotifications() {
    return FirebaseMessaging.onMessageOpenedApp.map(
      AppNotificationModel.fromRemoteMessage,
    );
  }

  @override
  Future<AppNotificationModel?> getInitialNotification() async {
    final message = await _firebaseMessaging.getInitialMessage();

    if (message == null) return null;

    return AppNotificationModel.fromRemoteMessage(message);
  }

  String _createGradeTopic(String gradeId) {
    final normalizedGradeId = gradeId.trim();

    if (!_validGradeId.hasMatch(normalizedGradeId)) {
      throw ArgumentError('Invalid notification grade ID.');
    }

    return '$_gradeTopicPrefix$normalizedGradeId';
  }
}
