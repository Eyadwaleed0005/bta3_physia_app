import '../../domain/entities/notification_inbox_item_entity.dart';

abstract interface class NotificationInboxDataSource {
  Stream<List<NotificationInboxItemEntity>> watchMyNotifications();

  Future<void> markAsRead({required String eventId});

  Future<void> markAllAsRead({required Set<String> eventIds});
}
