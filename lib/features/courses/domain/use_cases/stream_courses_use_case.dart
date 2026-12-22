import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/courses/domain/entities/courses_entity.dart';
import 'package:bta3_physia/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';

class StreamCoursesUseCase {
  const StreamCoursesUseCase({required CoursesRepository repository})
    : _repository = repository;

  final CoursesRepository _repository;

  Stream<Either<AppErrorModel, CoursesEntity>> call() {
    return _repository.streamCourses();
  }
}
