import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/lesson_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

class LessonQuizRepositoryImpl implements LessonQuizRepository {
  const LessonQuizRepositoryImpl({
    required LessonQuizRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LessonQuizRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, List<LessonQuizQuestionEntity>>> getLessonQuiz({
    required String lessonId,
  }) async {
    try {
      final questions = await _remoteDataSource.getLessonQuiz(
        lessonId: lessonId.trim(),
      );

      return Right(List<LessonQuizQuestionEntity>.unmodifiable(questions));
    } catch (error) {
      return Left(_mapRemoteError(error));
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
