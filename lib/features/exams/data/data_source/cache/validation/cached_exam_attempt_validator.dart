import '../../../../domain/entities/cached_exam_attempt_entity.dart';
import 'exam_attempt_answer_validator.dart';
import 'exam_attempt_identifier_validator.dart';

abstract final class CachedExamAttemptValidator {
  const CachedExamAttemptValidator._();

  static void validate(CachedExamAttemptEntity attempt) {
    ExamAttemptIdentifierValidator.validate(attempt.resultId);
    ExamAttemptIdentifierValidator.validate(attempt.examId);

    if (attempt.questionIds.isEmpty) {
      throw const FormatException('A cached exam attempt must have questions.');
    }

    final normalizedQuestionIds = attempt.questionIds
        .map(ExamAttemptIdentifierValidator.validate)
        .toSet();

    if (normalizedQuestionIds.length != attempt.questionIds.length) {
      throw const FormatException('Duplicate question IDs in cached attempt.');
    }

    final answeredQuestionIds = <String>{};

    for (final answer in attempt.selectedChoiceIndexes.entries) {
      final questionId = ExamAttemptIdentifierValidator.validate(answer.key);

      if (!normalizedQuestionIds.contains(questionId)) {
        throw const FormatException(
          'The answer belongs to an unknown question.',
        );
      }

      if (!answeredQuestionIds.add(questionId)) {
        throw const FormatException('Duplicate answer for the same question.');
      }

      ExamAttemptAnswerValidator.validateRequiredChoiceIndex(answer.value);
    }

    if (!attempt.expiresAt.isAfter(attempt.startedAt)) {
      throw const FormatException('The attempt must expire after it starts.');
    }

    if (attempt.isTimeExpired &&
        !attempt.isPendingSubmission &&
        !attempt.isSubmissionStopped) {
      throw const FormatException(
        'An expired attempt must be pending submission or stopped.',
      );
    }

    if (attempt.isSubmissionStopped && attempt.isPendingSubmission) {
      throw const FormatException(
        'A stopped attempt cannot be pending submission.',
      );
    }
  }
}
