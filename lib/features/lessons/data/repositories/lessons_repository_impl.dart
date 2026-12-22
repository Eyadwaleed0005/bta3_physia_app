import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_data_source/lessons_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/repositories/lessons_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

class LessonsRepositoryImpl implements LessonsRepository {
  const LessonsRepositoryImpl({
    required LessonsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LessonsRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<AppErrorModel, List<LessonEntity>>> streamLessons({
    required String courseId,
  }) async* {
    try {
      await for (final lessons in _remoteDataSource.streamLessons(
        courseId: courseId.trim(),
      )) {
        yield Right<AppErrorModel, List<LessonEntity>>(
          List<LessonEntity>.unmodifiable(lessons),
        );
      }
    } catch (error) {
      yield Left<AppErrorModel, List<LessonEntity>>(_mapRemoteError(error));
    }
  }

  @override
  Future<Either<AppErrorModel, LessonEntity>> getLessonById({
    required String lessonId,
  }) async {
    try {
      final lesson = await _remoteDataSource.getLessonById(
        lessonId: lessonId.trim(),
      );

      return Right<AppErrorModel, LessonEntity>(lesson);
    } catch (error) {
      return Left<AppErrorModel, LessonEntity>(_mapRemoteError(error));
    }
  }

  AppErrorModel _mapRemoteError(Object error) {
    if (error is AppErrorModel) {
      return error;
    }

    if (error is FirebaseException) {
      return FirebaseErrorHandler.handleFirestore(error.code);
    }

    return FirebaseErrorHandler.handleFirestore(
      FirebaseErrorCodes.unexpectedError,
    );
  }
}
