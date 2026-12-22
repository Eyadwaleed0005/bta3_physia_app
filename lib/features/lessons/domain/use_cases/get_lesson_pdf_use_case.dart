import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_pdf_entity.dart';
import 'package:bta3_physia/features/lessons/domain/repositories/lesson_pdf_repository.dart';
import 'package:dartz/dartz.dart';

class GetLessonPdfUseCase {
  const GetLessonPdfUseCase({required LessonPdfRepository repository})
    : _repository = repository;

  final LessonPdfRepository _repository;

  Future<Either<AppErrorModel, LessonPdfEntity>> call({
    required LessonEntity lesson,
  }) {
    return _repository.getLessonPdf(lesson: lesson);
  }
}
