import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:dartz/dartz.dart';

class GetLessonQuizUseCase {
  const GetLessonQuizUseCase({required LessonQuizRepository repository})
    : _repository = repository;

  final LessonQuizRepository _repository;

  Future<Either<AppErrorModel, List<LessonQuizQuestionEntity>>> call({
    required String lessonId,
  }) {
    return _repository.getLessonQuiz(lessonId: lessonId.trim());
  }
}
