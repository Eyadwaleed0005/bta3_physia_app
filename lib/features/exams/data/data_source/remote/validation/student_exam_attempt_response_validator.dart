import '../../../../domain/entities/student_exam_attempt_status.dart';

abstract final class StudentExamAttemptResponseValidator {
  const StudentExamAttemptResponseValidator._();

  static StudentExamAttemptStatus readStatus({
    required Object? value,
    required int? score,
    required DateTime? submittedAt,
  }) {
    final normalizedStatus = value?.toString().trim().toLowerCase() ?? '';

    switch (normalizedStatus) {
      case 'inprogress':
        if (score != null || submittedAt != null) {
          throw const FormatException(
            'An in-progress attempt must not have a score or submission date.',
          );
        }

        return StudentExamAttemptStatus.inProgress;

      case 'submitted':
        if (score == null || submittedAt == null) {
          throw const FormatException(
            'A submitted attempt must have a score and submission date.',
          );
        }

        return StudentExamAttemptStatus.submitted;

      default:
        throw const FormatException('Invalid exam attempt status.');
    }
  }
}
