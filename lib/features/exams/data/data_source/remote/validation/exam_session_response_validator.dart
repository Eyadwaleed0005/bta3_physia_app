import '../../../../domain/entities/student_exam_attempt_entity.dart';
import '../../../../domain/entities/student_exam_entity.dart';
import '../../../../domain/entities/student_exam_question_entity.dart';

abstract final class ExamSessionResponseValidator {
  const ExamSessionResponseValidator._();

  static void validate({
    required StudentExamEntity exam,
    required StudentExamAttemptEntity attempt,
    required List<StudentExamQuestionEntity> questions,
  }) {
    if (exam.examId != attempt.examId) {
      throw const FormatException('The attempt belongs to a different exam.');
    }

    if (attempt.totalScore != exam.totalScore) {
      throw const FormatException('The attempt total does not match the exam.');
    }

    if (questions.isEmpty || questions.length != exam.questionCount) {
      throw const FormatException(
        'The question count does not match the exam.',
      );
    }

    final questionIds = <String>{};
    final questionOrders = <int>{};
    var questionsTotalScore = 0;

    for (final question in questions) {
      if (question.examId != exam.examId) {
        throw const FormatException('A question belongs to a different exam.');
      }

      if (!questionIds.add(question.questionId)) {
        throw const FormatException('Duplicate exam question ID.');
      }

      if (!questionOrders.add(question.questionOrder)) {
        throw const FormatException('Duplicate exam question order.');
      }

      questionsTotalScore += question.degree;
    }

    if (questionsTotalScore != exam.totalScore) {
      throw const FormatException(
        'The sum of question scores does not match the exam total.',
      );
    }
  }
}
