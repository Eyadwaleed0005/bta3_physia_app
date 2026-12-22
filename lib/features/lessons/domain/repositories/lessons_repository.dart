import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:dartz/dartz.dart';

abstract class LessonsRepository {
  Stream<Either<AppErrorModel, List<LessonEntity>>> streamLessons({
    required String courseId,
  });

  Future<Either<AppErrorModel, LessonEntity>> getLessonById({
    required String lessonId,
  });
}
