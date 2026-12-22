import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/courses/domain/entities/courses_entity.dart';
import 'package:bta3_physia/features/courses/domain/repositories/courses_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../../../core/errors/handlers/firebase_error_handler.dart';
import '../../../../core/errors/handlers/firebase_error_codes.dart';

class CoursesRepositoryImpl implements CoursesRepository {
  const CoursesRepositoryImpl({
    required CoursesRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final CoursesRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<AppErrorModel, CoursesEntity>> streamCourses() async* {
    try {
      await for (final model in _remoteDataSource.streamCourses()) {
        yield Right<AppErrorModel, CoursesEntity>(model.toEntity());
      }
    } catch (error) {
      yield Left<AppErrorModel, CoursesEntity>(_mapRemoteError(error));
    }
  }

  @override
  Future<Either<AppErrorModel, CourseEntity>> getCourseById({
    required String courseId,
  }) async {
    try {
      final course = await _remoteDataSource.getCourseById(courseId: courseId);

      return Right<AppErrorModel, CourseEntity>(course);
    } catch (error) {
      return Left<AppErrorModel, CourseEntity>(_mapRemoteError(error));
    }
  }

  AppErrorModel _mapRemoteError(Object error) {
    if (error is AppErrorModel) {
      return error;
    }

    if (error is FirebaseAuthException) {
      return FirebaseErrorHandler.handleAuth(error.code);
    }

    if (error is FirebaseException) {
      return FirebaseErrorHandler.handleFirestore(error.code);
    }

    return FirebaseErrorHandler.handleFirestore(
      FirebaseErrorCodes.unexpectedError,
    );
  }
}
