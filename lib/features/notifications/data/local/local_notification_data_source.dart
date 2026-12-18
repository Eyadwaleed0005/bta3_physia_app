import '../models/app_notification_model.dart';

abstract interface class LocalNotificationDataSource {
  Future<void> initialize({bool requestPermission = true});

  Future<void> showNotification({required AppNotificationModel notification});

  Stream<AppNotificationModel> streamOpenedNotifications();

  Future<AppNotificationModel?> getInitialNotification();
}
