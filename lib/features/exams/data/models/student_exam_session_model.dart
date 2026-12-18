import 'package:bta3_physia/features/exams/data/data_source/remote/exam_cloud_functions.dart';
import 'package:bta3_physia/features/exams/data/data_source/remote/validation/exam_remote_response_validator.dart';
import 'package:bta3_physia/features/exams/data/data_source/remote/validation/exam_session_response_validator.dart';

import '../../domain/entities/student_exam_question_entity.dart';
import '../../domain/entities/student_exam_session_entity.dart';
import 'student_exam_attempt_model.dart';
import 'student_exam_model.dart';
import 'student_exam_question_model.dart';

class StudentExamSessionModel extends StudentExamSessionEntity {
  const StudentExamSessionModel({
    required super.exam,
    required super.attempt,
    required super.questions,
  });

  factory StudentExamSessionModel.fromMap(Map<String, dynamic> data) {
    final examData = ExamRemoteResponseValidator.readMap(
      data[ExamCloudFunctionFields.exam],
    );

    final attemptData = ExamRemoteResponseValidator.readMap(
      data[ExamCloudFunctionFields.attempt] ??
          data[ExamCloudFunctionFields.result],
    );

    final questionsData = ExamRemoteResponseValidator.readList(
      data[ExamCloudFunctionFields.questions],
    );

    final exam = StudentExamModel.fromMap(data: examData);
    final attempt = StudentExamAttemptModel.fromMap(data: attemptData);

    final questions = questionsData
        .map((questionData) {
          final questionMap = ExamRemoteResponseValidator.readMap(questionData);
          return StudentExamQuestionModel.fromMap(questionMap).toEntity();
        })
        .toList(growable: false);

    questions.sort(
      (first, second) => first.questionOrder.compareTo(second.questionOrder),
    );

    ExamSessionResponseValidator.validate(
      exam: exam,
      attempt: attempt,
      questions: questions,
    );

    return StudentExamSessionModel(
      exam: exam.toEntity(),
      attempt: attempt.toEntity(),
      questions: List<StudentExamQuestionEntity>.unmodifiable(questions),
    );
  }

  StudentExamSessionEntity toEntity() {
    return StudentExamSessionEntity(
      exam: exam,
      attempt: attempt,
      questions: questions,
    );
  }
}
