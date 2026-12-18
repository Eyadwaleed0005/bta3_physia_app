import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/app_notification_entity.dart';
import '../repositories/notification_repository.dart';

class ShowLocalNotificationUseCase {
  const ShowLocalNotificationUseCase({
    required NotificationRepository repository,
  }) : _repository = repository;

  final NotificationRepository _repository;

  Future<Either<AppErrorModel, void>> call({
    required AppNotificationEntity notification,
  }) {
    return _repository.showLocalNotification(notification: notification);
  }
}
