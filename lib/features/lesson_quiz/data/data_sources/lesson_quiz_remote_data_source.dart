import 'package:bta3_physia/features/lesson_quiz/data/models/lesson_quiz_question_model.dart';

abstract interface class LessonQuizRemoteDataSource {
  Future<List<LessonQuizQuestionModel>> getLessonQuiz({
    required String lessonId,
  });
}
