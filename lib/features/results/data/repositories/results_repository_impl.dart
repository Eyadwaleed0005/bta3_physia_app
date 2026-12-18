import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/results/domain/repository/results_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../domain/entities/student_exam_results_overview_entity.dart';
import '../data_sources/student_exam_results_remote_data_source.dart';

class ResultsRepositoryImpl implements ResultsRepository {
  const ResultsRepositoryImpl({required this._remoteDataSource});

  final StudentExamResultsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, StudentExamResultsOverviewEntity>>
  getMyResults() async {
    try {
      final overview = await _remoteDataSource.getMyResults();
      return Right(overview);
    } on FirebaseAuthException catch (error) {
      return Left(FirebaseErrorHandler.handleAuth(error.code));
    } on FirebaseException catch (error) {
      return Left(FirebaseErrorHandler.handleFirestore(error.code));
    } on FormatException {
      return Left(
        FirebaseErrorHandler.handleFirestore(
          FirebaseErrorCodes.invalidExamResultData,
        ),
      );
    }
  }
}
