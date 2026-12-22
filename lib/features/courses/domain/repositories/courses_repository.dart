import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/courses/domain/entities/courses_entity.dart';
import 'package:dartz/dartz.dart';

abstract class CoursesRepository {
  Stream<Either<AppErrorModel, CoursesEntity>> streamCourses();

  Future<Either<AppErrorModel, CourseEntity>> getCourseById({
    required String courseId,
  });
}
