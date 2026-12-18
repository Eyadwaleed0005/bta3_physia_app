import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/notification_inbox_item_entity.dart';

abstract interface class NotificationInboxRepository {
  Stream<Either<AppErrorModel, List<NotificationInboxItemEntity>>>
  watchMyNotifications();

  Future<Either<AppErrorModel, void>> markAsRead({required String eventId});

  Future<Either<AppErrorModel, void>> markAllAsRead({
    required Set<String> eventIds,
  });
}
