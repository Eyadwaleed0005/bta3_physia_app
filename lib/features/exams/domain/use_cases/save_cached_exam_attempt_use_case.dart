import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';

class SaveCachedExamAttemptUseCase {
  const SaveCachedExamAttemptUseCase({
    required ExamAttemptCacheRepository repository,
  }) : _repository = repository;

  final ExamAttemptCacheRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required CachedExamAttemptEntity attempt,
  }) {
    return _repository.saveAttempt(attempt: attempt);
  }
}
