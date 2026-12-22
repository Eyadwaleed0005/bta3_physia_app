import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_pdf_entity.dart';
import 'package:dartz/dartz.dart';

abstract class LessonPdfRepository {
  Future<Either<AppErrorModel, LessonPdfEntity>> getLessonPdf({
    required LessonEntity lesson,
  });

  Future<void> clearPdfCache();
}
