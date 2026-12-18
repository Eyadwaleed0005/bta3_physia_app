import 'package:bta3_physia/core/cache/errors/cache_error_handler.dart';
import 'package:bta3_physia/core/cache/errors/cache_error_model.dart';
import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/exams/data/data_source/cache/exam_attempt_cache_data_source.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/cached_exam_attempt_entity.dart';
import '../../domain/repositories/exam_attempt_cache_repository.dart';

class ExamAttemptCacheRepositoryImpl implements ExamAttemptCacheRepository {
  const ExamAttemptCacheRepositoryImpl({
    required ExamAttemptCacheDataSource cacheDataSource,
  }) : _cacheDataSource = cacheDataSource;

  final ExamAttemptCacheDataSource _cacheDataSource;

  @override
  Future<Either<AppErrorModel, CachedExamAttemptEntity?>> getAttempt({
    required String resultId,
  }) async {
    try {
      final attempt = await _cacheDataSource.getAttempt(resultId: resultId);
      return Right(attempt);
    } catch (_) {
      return Left(_cacheError(CacheErrorType.readFailed));
    }
  }

  @override
  Future<Either<AppErrorModel, List<CachedExamAttemptEntity>>>
  getAllAttempts() async {
    try {
      final attempts = await _cacheDataSource.getAllAttempts();
      return Right(List<CachedExamAttemptEntity>.unmodifiable(attempts));
    } catch (_) {
      return Left(_cacheError(CacheErrorType.readFailed));
    }
  }

  @override
  Future<Either<AppErrorModel, List<CachedExamAttemptEntity>>>
  getPendingSubmissions() async {
    try {
      final attempts = await _cacheDataSource.getPendingSubmissions();
      return Right(List<CachedExamAttemptEntity>.unmodifiable(attempts));
    } catch (_) {
      return Left(_cacheError(CacheErrorType.readFailed));
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> saveAttempt({
    required CachedExamAttemptEntity attempt,
  }) {
    return _write(() => _cacheDataSource.saveAttempt(attempt: attempt));
  }

  @override
  Future<Either<AppErrorModel, Unit>> saveAnswer({
    required String resultId,
    required String questionId,
    required int? selectedChoiceIndex,
  }) {
    return _write(
      () => _cacheDataSource.saveAnswer(
        resultId: resultId,
        questionId: questionId,
        selectedChoiceIndex: selectedChoiceIndex,
      ),
    );
  }

  @override
  Future<Either<AppErrorModel, Unit>> markPendingSubmission({
    required String resultId,
    required bool isTimeExpired,
  }) {
    return _write(
      () => _cacheDataSource.markPendingSubmission(
        resultId: resultId,
        isTimeExpired: isTimeExpired,
      ),
    );
  }

  @override
  Future<Either<AppErrorModel, Unit>> clearAttempt({required String resultId}) {
    return _write(() => _cacheDataSource.clearAttempt(resultId: resultId));
  }

  Future<Either<AppErrorModel, Unit>> _write(
    Future<void> Function() operation,
  ) async {
    try {
      await operation();
      return const Right(unit);
    } catch (_) {
      return Left(_cacheError(CacheErrorType.writeFailed));
    }
  }

  AppErrorModel _cacheError(CacheErrorType type) {
    final error = CacheErrorHandler.handle(type);

    return AppErrorModel(
      code: switch (type) {
        CacheErrorType.readFailed => 'cache_read_failed',
        CacheErrorType.writeFailed => 'cache_write_failed',
      },
      message: error.message,
      type: AppErrorType.unknown,
      isRetryable: true,
    );
  }
}
