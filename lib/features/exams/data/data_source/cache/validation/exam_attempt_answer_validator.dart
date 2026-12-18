import '../../../../domain/entities/cached_exam_attempt_entity.dart';
import 'exam_attempt_identifier_validator.dart';

abstract final class ExamAttemptAnswerValidator {
  const ExamAttemptAnswerValidator._();

  static void validateAnswerEditing({
    required CachedExamAttemptEntity attempt,
    required String questionId,
    required int? selectedChoiceIndex,
  }) {
    final normalizedQuestionId = ExamAttemptIdentifierValidator.validate(
      questionId,
    );

    validateOptionalChoiceIndex(selectedChoiceIndex);

    if (attempt.isTimeExpired || attempt.isPendingSubmission) {
      throw StateError(
        'Answers cannot be edited in the current attempt state.',
      );
    }

    if (!attempt.questionIds.contains(normalizedQuestionId)) {
      throw const FormatException(
        'The question does not belong to the attempt.',
      );
    }
  }

  static void validateOptionalChoiceIndex(int? selectedChoiceIndex) {
    if (selectedChoiceIndex == null) {
      return;
    }

    validateRequiredChoiceIndex(selectedChoiceIndex);
  }

  static void validateRequiredChoiceIndex(int selectedChoiceIndex) {
    if (selectedChoiceIndex < 0 || selectedChoiceIndex > 3) {
      throw const FormatException('The selected choice index must be 0 to 3.');
    }
  }
}
