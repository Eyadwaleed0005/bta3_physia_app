import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/live_session_entity.dart';
import '../repositories/live_repository.dart';

class WatchLiveSessionUseCase {
  const WatchLiveSessionUseCase(this._repository);

  final LiveRepository _repository;

  Stream<Either<AppErrorModel, LiveSessionEntity?>> call({
    void Function(String gradeName)? onGradeChanged,
  }) {
    return _repository.watchLiveSession(onGradeChanged: onGradeChanged);
  }
}
