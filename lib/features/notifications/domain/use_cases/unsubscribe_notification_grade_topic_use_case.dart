import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../repositories/notification_repository.dart';

class UnsubscribeNotificationGradeTopicUseCase {
  const UnsubscribeNotificationGradeTopicUseCase({
    required NotificationRepository repository,
  }) : _repository = repository;

  final NotificationRepository _repository;

  Future<Either<AppErrorModel, void>> call() {
    return _repository.unsubscribeFromCurrentGradeTopic();
  }
}
