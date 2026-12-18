import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../entities/student_exam_session_entity.dart';
import '../repositories/exam_attempt_cache_repository.dart';
import '../repositories/student_exams_repository.dart';

class StartStudentExamUseCase {
  const StartStudentExamUseCase({
    required StudentExamsRepository studentExamsRepository,
    required ExamAttemptCacheRepository cacheRepository,
  }) : _studentExamsRepository = studentExamsRepository,
       _cacheRepository = cacheRepository;

  final StudentExamsRepository _studentExamsRepository;
  final ExamAttemptCacheRepository _cacheRepository;

  Future<Either<AppErrorModel, StudentExamSessionEntity>> call({
    required String examId,
  }) async {
    final sessionResult = await _studentExamsRepository.startExam(
      examId: examId,
    );

    return sessionResult.fold<
      Future<Either<AppErrorModel, StudentExamSessionEntity>>
    >((error) async => Left(error), (session) async {
      final cacheResult = await _cacheRepository.saveAttempt(
        attempt: _createCachedAttempt(session),
      );

      return cacheResult.fold((error) => Left(error), (_) => Right(session));
    });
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
