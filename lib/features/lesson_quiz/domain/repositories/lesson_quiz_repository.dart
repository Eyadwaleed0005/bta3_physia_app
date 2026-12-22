import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:dartz/dartz.dart';

abstract class LessonQuizRepository {
  Future<Either<AppErrorModel, List<LessonQuizQuestionEntity>>> getLessonQuiz({
    required String lessonId,
  });
}
