import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/exams/domain/entities/cached_exam_attempt_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_session_entity.dart';
import 'package:dartz/dartz.dart';

abstract final class ExamSessionCacheCompatibilityValidator {
  const ExamSessionCacheCompatibilityValidator._();

  static Either<AppErrorModel, Unit> validate({
    required StudentExamSessionEntity session,
    required CachedExamAttemptEntity cachedAttempt,
  }) {
    final cachedExamId = cachedAttempt.examId.trim();

    if (cachedAttempt.resultId.trim() != session.attempt.resultId.trim() ||
        cachedExamId != session.exam.examId.trim() ||
        cachedExamId != session.attempt.examId.trim()) {
      return _invalidCache();
    }

    if (!cachedAttempt.startedAt.isAtSameMomentAs(session.attempt.startedAt) ||
        !cachedAttempt.expiresAt.isAtSameMomentAs(session.attempt.expiresAt)) {
      return _invalidCache();
    }

    final cachedQuestionIds = cachedAttempt.questionIds
        .map((id) => id.trim())
        .toSet();

    final sessionQuestionIds = session.questions
        .map((question) => question.questionId.trim())
        .toSet();

    if (cachedQuestionIds.length != cachedAttempt.questionIds.length ||
        sessionQuestionIds.length != session.questions.length ||
        cachedQuestionIds.length != sessionQuestionIds.length ||
        !cachedQuestionIds.containsAll(sessionQuestionIds)) {
      return _invalidCache();
    }

    return const Right(unit);
  }

  static Either<AppErrorModel, Unit> _invalidCache() {
    return Left(FirebaseErrorHandler.handleInvalidExamAttemptCache());
  }
}
