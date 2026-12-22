import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/get_lesson_pdf_use_case.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_pdf_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonPdfCubit extends Cubit<LessonPdfState> {
  LessonPdfCubit({required GetLessonPdfUseCase getLessonPdfUseCase})
    : _getLessonPdfUseCase = getLessonPdfUseCase,
      super(const LessonPdfInitial());

  final GetLessonPdfUseCase _getLessonPdfUseCase;

  LessonEntity? _lesson;
  bool _isLoading = false;

  Future<void> loadPdf({required LessonEntity lesson}) async {
    if (isClosed || _isLoading) {
      return;
    }

    _lesson = lesson;

    if (!lesson.hasPdf) {
      emit(const LessonPdfEmpty());
      return;
    }

    _isLoading = true;
    emit(const LessonPdfLoading());

    try {
      final result = await _getLessonPdfUseCase(lesson: lesson);

      if (isClosed) {
        return;
      }

      result.fold((error) => emit(LessonPdfFailure(error: error)), (pdf) {
        if (pdf.bytes.isEmpty) {
          emit(const LessonPdfEmpty());
          return;
        }

        emit(LessonPdfSuccess(pdfBytes: pdf.bytes));
      });
    } finally {
      _isLoading = false;
    }
  }

  Future<void> retry() async {
    final lesson = _lesson;

    if (lesson == null) {
      return;
    }

    await loadPdf(lesson: lesson);
  }
}
