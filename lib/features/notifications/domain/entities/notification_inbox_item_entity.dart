import 'app_notification_entity.dart';

class NotificationInboxItemEntity {
  const NotificationInboxItemEntity({
    required this.notification,
    required this.createdAt,
    required this.isRead,
  });

  final AppNotificationEntity notification;
  final DateTime createdAt;
  final bool isRead;
}
