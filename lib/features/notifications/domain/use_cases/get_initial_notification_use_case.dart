import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/app_notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetInitialNotificationUseCase {
  const GetInitialNotificationUseCase({required this._repository});

  final NotificationRepository _repository;

  Future<Either<AppErrorModel, AppNotificationEntity?>> call() {
    return _repository.getInitialNotification();
  }
}
