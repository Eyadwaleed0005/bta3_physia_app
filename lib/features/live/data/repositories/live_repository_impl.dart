import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../domain/entities/live_session_entity.dart';
import '../../domain/repositories/live_repository.dart';
import '../data_sources/live_remote_data_source.dart';

class LiveRepositoryImpl implements LiveRepository {
  const LiveRepositoryImpl({required LiveRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final LiveRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<AppErrorModel, LiveSessionEntity?>> watchLiveSession({
    void Function(String gradeName)? onGradeChanged,
  }) async* {
    try {
      await for (final session in _remoteDataSource.watchLiveSession(
        onGradeChanged: onGradeChanged,
      )) {
        yield Right(session?.toEntity());
      }
    } on FirebaseAuthException catch (error) {
      yield Left(FirebaseErrorHandler.handleAuth(error.code));
    } on FirebaseException catch (error) {
      yield Left(FirebaseErrorHandler.handleFirestore(error.code));
    }
  }
}
