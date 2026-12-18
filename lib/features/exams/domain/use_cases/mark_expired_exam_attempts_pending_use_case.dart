import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';

class MarkExpiredExamAttemptsPendingUseCase {
  const MarkExpiredExamAttemptsPendingUseCase({
    required ExamAttemptCacheRepository repository,
  }) : _repository = repository;

  final ExamAttemptCacheRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({DateTime? currentDate}) async {
    final now = (currentDate ?? DateTime.now()).toUtc();
    final attemptsResult = await _repository.getAllAttempts();

    return attemptsResult.fold<Future<Either<AppErrorModel, Unit>>>(
      (error) async => Left(error),
      (List<CachedExamAttemptEntity> attempts) async {
        for (final attempt in attempts) {
          if (attempt.isPendingSubmission || attempt.isSubmissionStopped) {
            continue;
          }

          if (attempt.expiresAt.toUtc().isAfter(now)) {
            continue;
          }

          final markResult = await _repository.markPendingSubmission(
            resultId: attempt.resultId,
            isTimeExpired: true,
          );

          final markError = markResult.fold<AppErrorModel?>(
            (error) => error,
            (_) => null,
          );

          if (markError != null) {
            return Left(markError);
          }
        }

        return const Right(unit);
      },
    );
  }
}
