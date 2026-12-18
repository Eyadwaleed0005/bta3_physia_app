import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/notification_inbox_item_entity.dart';
import '../repositories/notification_inbox_repository.dart';

class WatchMyNotificationsUseCase {
  const WatchMyNotificationsUseCase({
    required NotificationInboxRepository repository,
  }) : _repository = repository;

  final NotificationInboxRepository _repository;

  Stream<Either<AppErrorModel, List<NotificationInboxItemEntity>>> call() {
    return _repository.watchMyNotifications();
  }
}
