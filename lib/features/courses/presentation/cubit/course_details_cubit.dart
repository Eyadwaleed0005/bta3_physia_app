import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/courses/domain/use_cases/get_course_by_id_use_case.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/stream_lessons_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  CourseDetailsCubit({
    required GetCourseByIdUseCase getCourseByIdUseCase,
    required StreamLessonsUseCase streamLessonsUseCase,
  }) : _getCourseByIdUseCase = getCourseByIdUseCase,
       _streamLessonsUseCase = streamLessonsUseCase,
       super(const CourseDetailsState());

  final GetCourseByIdUseCase _getCourseByIdUseCase;
  final StreamLessonsUseCase _streamLessonsUseCase;

  StreamSubscription<Either<AppErrorModel, List<LessonEntity>>>?
  _lessonsSubscription;
  String? _courseId;
  bool _isLoading = false;

  Future<void> load({required String courseId}) async {
    final normalizedCourseId = courseId.trim();

    if (isClosed || _isLoading) {
      return;
    }

    if (normalizedCourseId.isEmpty) {
      emit(
        const CourseDetailsState(
          courseStatus: CourseDetailsStatus.failure,
          courseErrorMessage: 'تعذّر العثور على الكورس.',
        ),
      );
      return;
    }

    _courseId = normalizedCourseId;
    _isLoading = true;

    try {
      await _cancelLessonsSubscription();

      if (isClosed) {
        return;
      }

      emit(const CourseDetailsState());

      final result = await _getCourseByIdUseCase(courseId: normalizedCourseId);

      if (isClosed) {
        return;
      }

      result.fold(_emitCourseFailure, (course) {
        emit(
          CourseDetailsState(
            courseStatus: CourseDetailsStatus.success,
            lessonsStatus: CourseDetailsStatus.loading,
            course: course,
          ),
        );

        _listenToLessons(courseId: normalizedCourseId);
      });
    } finally {
      _isLoading = false;
    }
  }

  Future<void> retry() async {
    final courseId = _courseId;

    if (courseId == null) {
      return;
    }

    await load(courseId: courseId);
  }

  Future<void> retryLessons() async {
    final courseId = _courseId;

    if (isClosed || _isLoading || courseId == null || state.course == null) {
      return;
    }

    await _cancelLessonsSubscription();

    if (isClosed) {
      return;
    }

    emit(
      CourseDetailsState(
        courseStatus: CourseDetailsStatus.success,
        lessonsStatus: CourseDetailsStatus.loading,
        course: state.course,
      ),
    );

    _listenToLessons(courseId: courseId);
  }

  void _listenToLessons({required String courseId}) {
    _lessonsSubscription = _streamLessonsUseCase(courseId: courseId).listen(
      _onLessonsResult,
      onError: (Object error, StackTrace stackTrace) {
        _emitLessonsFailure(
          FirebaseErrorHandler.handleFirestore(
            FirebaseErrorCodes.unexpectedError,
          ).message,
        );
      },
    );
  }

  void _onLessonsResult(Either<AppErrorModel, List<LessonEntity>> result) {
    if (isClosed) {
      return;
    }

    result.fold(
      (error) => _emitLessonsFailure(error.message),
      (lessons) => emit(
        CourseDetailsState(
          courseStatus: CourseDetailsStatus.success,
          lessonsStatus: lessons.isEmpty
              ? CourseDetailsStatus.empty
              : CourseDetailsStatus.success,
          course: state.course,
          lessons: lessons,
        ),
      ),
    );
  }

  void _emitCourseFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      CourseDetailsState(
        courseStatus: CourseDetailsStatus.failure,
        courseErrorMessage: error.message,
      ),
    );
  }

  void _emitLessonsFailure(String message) {
    if (isClosed) {
      return;
    }

    emit(
      CourseDetailsState(
        courseStatus: CourseDetailsStatus.success,
        lessonsStatus: CourseDetailsStatus.failure,
        course: state.course,
        lessons: state.lessons,
        lessonsErrorMessage: message,
      ),
    );
  }

  Future<void> _cancelLessonsSubscription() async {
    final subscription = _lessonsSubscription;
    _lessonsSubscription = null;

    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelLessonsSubscription();

    return super.close();
  }
}
