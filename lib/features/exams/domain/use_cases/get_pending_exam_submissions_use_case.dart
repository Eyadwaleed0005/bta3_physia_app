import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';

class GetPendingExamSubmissionsUseCase {
  const GetPendingExamSubmissionsUseCase({
    required ExamAttemptCacheRepository repository,
  }) : _repository = repository;

  final ExamAttemptCacheRepository _repository;

  Future<Either<AppErrorModel, List<CachedExamAttemptEntity>>> call() {
    return _repository.getPendingSubmissions();
  }
}
