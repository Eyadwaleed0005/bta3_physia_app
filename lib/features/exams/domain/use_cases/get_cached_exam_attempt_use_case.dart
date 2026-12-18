import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';

class GetCachedExamAttemptUseCase {
  const GetCachedExamAttemptUseCase({
    required ExamAttemptCacheRepository repository,
  }) : _repository = repository;

  final ExamAttemptCacheRepository _repository;

  Future<Either<AppErrorModel, CachedExamAttemptEntity>> call({
    required String resultId,
  }) async {
    final result = await _repository.getAttempt(resultId: resultId);

    return result.fold<Either<AppErrorModel, CachedExamAttemptEntity>>(
      (error) => Left(error),
      (attempt) {
        if (attempt == null) {
          return Left(FirebaseErrorHandler.handleCachedExamAttemptNotFound());
        }

        return Right(attempt);
      },
    );
  }
}
