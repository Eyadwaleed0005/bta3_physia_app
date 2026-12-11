import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../data_sources/home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl({required HomeRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final HomeRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, HomeEntity>> getHomeData({
    OnHomeHeaderChanged? onHeaderChanged,
  }) async {
    try {
      final home = await _remoteDataSource.getHomeData(
        onHeaderChanged: onHeaderChanged,
      );

      return Right(home.toEntity());
    } on FirebaseAuthException catch (error) {
      return Left(FirebaseErrorHandler.handleAuth(error.code));
    } on FirebaseException catch (error) {
      return Left(FirebaseErrorHandler.handleFirestore(error.code));
    } on TypeError {
      return Left(
        FirebaseErrorHandler.handleFirestore(
          FirebaseErrorCodes.invalidHomeData,
        ),
      );
    }
  }
}
