import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../entities/student_exam_session_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';
import '../repositories/student_exams_repository.dart';
import '../validators/exam_session_cache_compatibility_validator.dart';

class ResumeStudentExamUseCase {
  const ResumeStudentExamUseCase({
    required StudentExamsRepository studentExamsRepository,
    required ExamAttemptCacheRepository cacheRepository,
  }) : _studentExamsRepository = studentExamsRepository,
       _cacheRepository = cacheRepository;

  final StudentExamsRepository _studentExamsRepository;
  final ExamAttemptCacheRepository _cacheRepository;

  Future<Either<AppErrorModel, StudentExamSessionEntity>> call({
    required String examId,
    required String resultId,
  }) async {
    final sessionResult = await _studentExamsRepository.resumeExam(
      examId: examId,
      resultId: resultId,
    );

    return sessionResult
        .fold<Future<Either<AppErrorModel, StudentExamSessionEntity>>>(
          (error) async => Left(error),
          (session) async {
            final cachedResult = await _cacheRepository.getAttempt(
              resultId: session.attempt.resultId,
            );

            return cachedResult
                .fold<Future<Either<AppErrorModel, StudentExamSessionEntity>>>(
                  (error) async => Left(error),
                  (cachedAttempt) async {
                    if (cachedAttempt != null) {
                      return _validateCachedAttempt(
                        session: session,
                        cachedAttempt: cachedAttempt,
                      );
                    }

                    final saveResult = await _cacheRepository.saveAttempt(
                      attempt: _createCachedAttempt(session),
                    );

                    return saveResult.fold(
                      (error) => Left(error),
                      (_) => Right(session),
                    );
                  },
                );
          },
        );
  }

  Either<AppErrorModel, StudentExamSessionEntity> _validateCachedAttempt({
    required StudentExamSessionEntity session,
    required CachedExamAttemptEntity cachedAttempt,
  }) {
    final result = ExamSessionCacheCompatibilityValidator.validate(
      session: session,
      cachedAttempt: cachedAttempt,
    );

    return result.fold((error) => Left(error), (_) => Right(session));
  }

  CachedExamAttemptEntity _createCachedAttempt(
    StudentExamSessionEntity session,
  ) {
    return CachedExamAttemptEntity(
      resultId: session.attempt.resultId,
      examId: session.exam.examId,
      questionIds: List<String>.unmodifiable(
        session.questions.map((question) => question.questionId),
      ),
      selectedChoiceIndexes: const <String, int>{},
      startedAt: session.attempt.startedAt,
      expiresAt: session.attempt.expiresAt,
      isTimeExpired: false,
      isPendingSubmission: false,
      updatedAt: DateTime.now().toUtc(),
    );
  }
}
