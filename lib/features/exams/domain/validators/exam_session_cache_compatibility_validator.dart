import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:dartz/dartz.dart';

import '../entities/cached_exam_attempt_entity.dart';
import '../entities/student_exam_session_entity.dart';

abstract final class ExamSessionCacheCompatibilityValidator {
  const ExamSessionCacheCompatibilityValidator._();

  static Either<AppErrorModel, Unit> validate({
    required StudentExamSessionEntity session,
    required CachedExamAttemptEntity cachedAttempt,
  }) {
    final cachedResultId = cachedAttempt.resultId.trim();
    final sessionResultId = session.attempt.resultId.trim();

    final cachedExamId = cachedAttempt.examId.trim();
    final sessionExamId = session.exam.examId.trim();
    final attemptExamId = session.attempt.examId.trim();

    if (cachedResultId != sessionResultId ||
        cachedExamId != sessionExamId ||
        cachedExamId != attemptExamId) {
      return _invalidCache();
    }

    if (!cachedAttempt.startedAt.isAtSameMomentAs(session.attempt.startedAt) ||
        !cachedAttempt.expiresAt.isAtSameMomentAs(session.attempt.expiresAt)) {
      return _invalidCache();
    }

    final cachedQuestionIds = cachedAttempt.questionIds
        .map((questionId) => questionId.trim())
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
