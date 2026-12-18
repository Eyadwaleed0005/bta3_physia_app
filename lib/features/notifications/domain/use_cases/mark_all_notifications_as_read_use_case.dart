import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../repositories/notification_inbox_repository.dart';

class MarkAllNotificationsAsReadUseCase {
  const MarkAllNotificationsAsReadUseCase({
    required NotificationInboxRepository repository,
  }) : _repository = repository;

  final NotificationInboxRepository _repository;

  Future<Either<AppErrorModel, void>> call({required Set<String> eventIds}) {
    return _repository.markAllAsRead(eventIds: eventIds);
  }
}
