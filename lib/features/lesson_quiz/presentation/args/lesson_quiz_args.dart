import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_result_entity.dart';

class LessonQuizArgs {
  const LessonQuizArgs({
    required this.lessonId,
    required this.lessonTitle,
    required this.courseTitle,
  });

  final String lessonId;
  final String lessonTitle;
  final String courseTitle;

  LessonQuizResultEntity toResult({
    required List<LessonQuizQuestionEntity> questions,
    required Map<String, int> selectedChoices,
    required DateTime submittedAt,
  }) {
    return LessonQuizResultEntity(
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      courseTitle: courseTitle,
      questions: questions,
      selectedChoices: selectedChoices,
      submittedAt: submittedAt,
    );
  }
}
