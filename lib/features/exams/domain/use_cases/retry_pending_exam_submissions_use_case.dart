import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';
import 'mark_expired_exam_attempts_pending_use_case.dart';
import 'submit_student_exam_use_case.dart';

class RetryPendingExamSubmissionsUseCase {
  const RetryPendingExamSubmissionsUseCase({
    required ExamAttemptCacheRepository cacheRepository,
    required MarkExpiredExamAttemptsPendingUseCase
    markExpiredExamAttemptsPendingUseCase,
    required SubmitStudentExamUseCase submitStudentExamUseCase,
  }) : _cacheRepository = cacheRepository,
       _markExpiredExamAttemptsPendingUseCase =
           markExpiredExamAttemptsPendingUseCase,
       _submitStudentExamUseCase = submitStudentExamUseCase;

  final ExamAttemptCacheRepository _cacheRepository;
  final MarkExpiredExamAttemptsPendingUseCase
  _markExpiredExamAttemptsPendingUseCase;
  final SubmitStudentExamUseCase _submitStudentExamUseCase;

  Future<Either<AppErrorModel, Unit>> call() async {
    final preparationResult = await _markExpiredExamAttemptsPendingUseCase();

    final preparationError = preparationResult.fold<AppErrorModel?>(
      (error) => error,
      (_) => null,
    );

    if (preparationError != null) {
      return Left(preparationError);
    }

    final pendingResult = await _cacheRepository.getPendingSubmissions();

    return pendingResult.fold<Future<Either<AppErrorModel, Unit>>>(
      (error) async => Left(error),
      (List<CachedExamAttemptEntity> attempts) async {
        AppErrorModel? firstError;

        for (final attempt in attempts) {
          final submission = attempt.toSubmission(
            isAutomatic: attempt.isTimeExpired,
          );

          final result = await _submitStudentExamUseCase(
            submission: submission,
          );

          result.fold<void>((error) {
            firstError ??= error;
          }, (_) {});
        }

        final submissionError = firstError;

        if (submissionError != null) {
          return Left(submissionError);
        }

        return const Right(unit);
      },
    );
  }
}
