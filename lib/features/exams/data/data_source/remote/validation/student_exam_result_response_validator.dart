import 'exam_remote_response_validator.dart';

abstract final class StudentExamResultResponseValidator {
  const StudentExamResultResponseValidator._();

  static void validate({
    required int score,
    required int totalScore,
    required int correctAnswers,
    required int wrongAnswers,
    required int unansweredQuestions,
  }) {
    ExamRemoteResponseValidator.ensurePositive(totalScore);

    ExamRemoteResponseValidator.ensureNotNegative(score);
    ExamRemoteResponseValidator.ensureNotNegative(correctAnswers);
    ExamRemoteResponseValidator.ensureNotNegative(wrongAnswers);
    ExamRemoteResponseValidator.ensureNotNegative(unansweredQuestions);

    if (score > totalScore) {
      throw const FormatException('The exam score exceeds the total score.');
    }

    final totalQuestions = correctAnswers + wrongAnswers + unansweredQuestions;

    if (totalQuestions <= 0) {
      throw const FormatException('The exam result must include questions.');
    }

    if (correctAnswers == 0 && score != 0) {
      throw const FormatException(
        'A score requires at least one correct answer.',
      );
    }

    if (correctAnswers > 0 && score == 0) {
      throw const FormatException(
        'Correct answers must contribute to the score.',
      );
    }

    final allAnswersAreCorrect = wrongAnswers == 0 && unansweredQuestions == 0;

    if (allAnswersAreCorrect && score != totalScore) {
      throw const FormatException(
        'All correct answers must earn the full score.',
      );
    }

    if (score == totalScore && !allAnswersAreCorrect) {
      throw const FormatException(
        'A full score requires all answers to be correct.',
      );
    }
  }
}
