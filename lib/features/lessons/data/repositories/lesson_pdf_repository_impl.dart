import 'dart:typed_data';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/cache/lesson_pdf_cache_local_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/remote/lesson_pdf_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_pdf_entity.dart';
import 'package:bta3_physia/features/lessons/domain/repositories/lesson_pdf_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

class LessonPdfRepositoryImpl implements LessonPdfRepository {
  const LessonPdfRepositoryImpl({
    required LessonPdfCacheLocalDataSource cacheLocalDataSource,
    required LessonPdfRemoteDataSource remoteDataSource,
  }) : _cacheLocalDataSource = cacheLocalDataSource,
       _remoteDataSource = remoteDataSource;

  final LessonPdfCacheLocalDataSource _cacheLocalDataSource;
  final LessonPdfRemoteDataSource _remoteDataSource;

  @override
  Future<Either<AppErrorModel, LessonPdfEntity>> getLessonPdf({
    required LessonEntity lesson,
  }) async {
    final cachedPdf = await _getCurrentCachedPdf(lesson);

    if (cachedPdf != null) {
      return Right(
        LessonPdfEntity(bytes: cachedPdf, source: LessonPdfSource.cache),
      );
    }

    final storagePath = lesson.pdfStoragePath?.trim() ?? '';
    final fileSize = lesson.pdfFileSize ?? 0;

    try {
      final pdfBytes = await _remoteDataSource.getPdfBytes(
        storagePath: storagePath,
        fileSize: fileSize,
      );

      await _cachePdf(lesson: lesson, pdfBytes: pdfBytes);

      return Right(
        LessonPdfEntity(
          bytes: pdfBytes,
          source: LessonPdfSource.firebaseStorage,
        ),
      );
    } catch (error) {
      return _getStaleCacheOrFailure(
        lesson: lesson,
        error: _mapPdfError(error),
      );
    }
  }

  Future<Either<AppErrorModel, LessonPdfEntity>> _getStaleCacheOrFailure({
    required LessonEntity lesson,
    required AppErrorModel error,
  }) async {
    final staleCachedPdf = await _getLatestCachedPdf(lessonId: lesson.lessonId);

    if (staleCachedPdf != null) {
      return Right(
        LessonPdfEntity(
          bytes: staleCachedPdf,
          source: LessonPdfSource.staleCache,
        ),
      );
    }

    return Left(error);
  }

  Future<Uint8List?> _getCurrentCachedPdf(LessonEntity lesson) async {
    final updatedAt = lesson.updatedAt;

    if (updatedAt == null) {
      return null;
    }

    try {
      return await _cacheLocalDataSource.getCachedPdf(
        lessonId: lesson.lessonId,
        updatedAt: updatedAt,
        expectedFileSize: lesson.pdfFileSize ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _getLatestCachedPdf({required String lessonId}) async {
    try {
      return await _cacheLocalDataSource.getLatestCachedPdf(lessonId: lessonId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _cachePdf({
    required LessonEntity lesson,
    required Uint8List pdfBytes,
  }) async {
    final updatedAt = lesson.updatedAt;

    if (updatedAt == null) {
      return;
    }

    try {
      await _cacheLocalDataSource.cachePdf(
        lessonId: lesson.lessonId,
        updatedAt: updatedAt,
        pdfBytes: pdfBytes,
      );
    } catch (_) {}
  }

  @override
  Future<void> clearPdfCache() async {
    try {
      await _cacheLocalDataSource.clearCache();
    } catch (_) {}
  }

  AppErrorModel _mapPdfError(Object error) {
    if (error is AppErrorModel) {
      return error;
    }

    if (error is FirebaseException) {
      return switch (error.code) {
        'object-not-found' => const AppErrorModel(
          code: 'pdf_not_found',
          message: 'ملف الدرس غير متاح حاليًا.',
          type: AppErrorType.notFound,
          isRetryable: false,
        ),
        'unauthorized' ||
        'permission-denied' => FirebaseErrorHandler.handleFirestore(
          FirebaseErrorCodes.permissionDenied,
        ),
        'file-too-large' => const AppErrorModel(
          code: 'pdf_too_large',
          message: 'حجم ملف الدرس أكبر من المسموح.',
          type: AppErrorType.validation,
          isRetryable: false,
        ),
        'invalid-argument' => const AppErrorModel(
          code: 'pdf_invalid_data',
          message: 'بيانات ملف الدرس غير صالحة.',
          type: AppErrorType.validation,
          isRetryable: false,
        ),
        _ => FirebaseErrorHandler.handleFirestore(error.code),
      };
    }

    return FirebaseErrorHandler.handleFirestore(
      FirebaseErrorCodes.unexpectedError,
    );
  }
}
