import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../repositories/notification_repository.dart';

class SyncNotificationGradeTopicUseCase {
  const SyncNotificationGradeTopicUseCase({
    required NotificationRepository repository,
  }) : _repository = repository;

  final NotificationRepository _repository;

  Future<Either<AppErrorModel, void>> call({required String gradeId}) {
    return _repository.syncGradeTopic(gradeId: gradeId);
  }
}
