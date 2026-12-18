import '../../../../domain/entities/submit_student_exam_entity.dart';
import 'exam_remote_identifier_validator.dart';

abstract final class ExamSubmissionValidator {
  const ExamSubmissionValidator._();

  static void validate(SubmitStudentExamEntity submission) {
    ExamRemoteIdentifierValidator.validate(submission.examId);
    ExamRemoteIdentifierValidator.validate(submission.resultId);

    final questionIds = <String>{};

    for (final answer in submission.answers) {
      final questionId = ExamRemoteIdentifierValidator.validate(
        answer.questionId,
      );

      if (!questionIds.add(questionId)) {
        throw const FormatException(
          'Duplicate exam answer for the same question.',
        );
      }

      if (!answer.hasValidChoiceIndex) {
        throw const FormatException(
          'The selected choice index must be 0 to 3.',
        );
      }
    }
  }
}
