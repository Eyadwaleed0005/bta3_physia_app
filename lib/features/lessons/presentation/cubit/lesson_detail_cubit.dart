import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/get_lesson_by_id_use_case.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonDetailCubit extends Cubit<LessonDetailState> {
  LessonDetailCubit({required GetLessonByIdUseCase getLessonByIdUseCase})
    : _getLessonByIdUseCase = getLessonByIdUseCase,
      super(const LessonDetailState());

  final GetLessonByIdUseCase _getLessonByIdUseCase;
  final Map<String, LessonEntity> _lessonsCache = <String, LessonEntity>{};

  bool _isLoading = false;

  Future<void> load({
    required List<String> lessonIds,
    required int lessonIndex,
    required String courseTitle,
  }) async {
    if (isClosed) {
      return;
    }

    final normalizedLessonIds = lessonIds
        .map((lessonId) => lessonId.trim())
        .where((lessonId) => lessonId.isNotEmpty)
        .toList(growable: false);

    if (normalizedLessonIds.isEmpty) {
      emit(
        LessonDetailState(
          courseTitle: courseTitle,
          viewMode: LessonDetailViewMode.failure,
          errorMessage: 'لا توجد دروس متاحة في هذا الكورس.',
        ),
      );
      return;
    }

    final normalizedIndex = lessonIndex.clamp(
      0,
      normalizedLessonIds.length - 1,
    );

    emit(
      LessonDetailState(
        lessonIds: normalizedLessonIds,
        lessonIndex: normalizedIndex,
        courseTitle: courseTitle,
        viewMode: LessonDetailViewMode.loading,
      ),
    );

    await _fetchLesson(normalizedIndex);
  }

  Future<void> next() async {
    if (!state.hasNext) {
      return;
    }

    await _fetchLesson(state.lessonIndex + 1);
  }

  Future<void> previous() async {
    if (!state.hasPrevious) {
      return;
    }

    await _fetchLesson(state.lessonIndex - 1);
  }

  Future<void> retry() async {
    await _fetchLesson(state.lessonIndex);
  }

  Future<void> _fetchLesson(int lessonIndex) async {
    if (isClosed || _isLoading) {
      return;
    }

    if (lessonIndex < 0 || lessonIndex >= state.lessonIds.length) {
      return;
    }

    final lessonId = state.lessonIds[lessonIndex];
    final cachedLesson = _lessonsCache[lessonId];

    if (cachedLesson != null) {
      emit(
        state.copyWith(
          lessonIndex: lessonIndex,
          viewMode: LessonDetailViewMode.available,
          lesson: cachedLesson,
          clearError: true,
        ),
      );
      return;
    }

    _isLoading = true;

    try {
      emit(
        state.copyWith(
          lessonIndex: lessonIndex,
          viewMode: LessonDetailViewMode.loading,
          clearError: true,
        ),
      );

      final result = await _getLessonByIdUseCase(lessonId: lessonId);

      if (isClosed) {
        return;
      }

      result.fold(
        (error) => emit(
          state.copyWith(
            viewMode: LessonDetailViewMode.failure,
            errorMessage: error.message,
          ),
        ),
        (lesson) {
          _lessonsCache[lessonId] = lesson;

          emit(
            state.copyWith(
              viewMode: LessonDetailViewMode.available,
              lesson: lesson,
              clearError: true,
            ),
          );
        },
      );
    } finally {
      _isLoading = false;
    }
  }
}
