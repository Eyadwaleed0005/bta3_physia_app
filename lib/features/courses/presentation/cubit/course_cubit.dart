import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/courses/domain/entities/courses_entity.dart';
import 'package:bta3_physia/features/courses/domain/use_cases/stream_courses_use_case.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CourseCubit extends Cubit<CourseState> {
  CourseCubit({required StreamCoursesUseCase streamCoursesUseCase})
    : _streamCoursesUseCase = streamCoursesUseCase,
      super(const CourseState());

  final StreamCoursesUseCase _streamCoursesUseCase;

  StreamSubscription<Either<AppErrorModel, CoursesEntity>>? _subscription;
  bool _isLoading = false;

  Future<void> load() async {
    if (isClosed || _isLoading) {
      return;
    }

    _isLoading = true;

    try {
      await _cancelSubscription();

      if (isClosed) {
        return;
      }

      emit(state.copyWith(viewMode: CourseViewMode.loading, clearError: true));

      _subscription = _streamCoursesUseCase().listen(
        _onCoursesResult,
        onError: (Object error, StackTrace stackTrace) {
          if (isClosed) {
            return;
          }
          _emitFailure(
            FirebaseErrorHandler.handleFirestore(
              FirebaseErrorCodes.unexpectedError,
            ),
          );
        },
      );
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refresh() => load();

  void setFilter(CourseFilter filter) {
    if (isClosed || state.filter == filter) {
      return;
    }

    emit(state.copyWith(filter: filter));
  }

  void updateQuery(String query) {
    if (isClosed) {
      return;
    }

    emit(state.copyWith(query: query));
  }

  void _onCoursesResult(Either<AppErrorModel, CoursesEntity> result) {
    if (isClosed) {
      return;
    }

    result.fold(
      (error) => _emitFailure(error),
      (data) => emit(
        CourseState(
          studentName: data.studentName,
          studentEmail: data.studentEmail,
          gradeName: data.gradeName,
          viewMode: data.courses.isEmpty
              ? CourseViewMode.empty
              : CourseViewMode.success,
          filter: state.filter,
          query: state.query,
          courses: data.courses,
        ),
      ),
    );
  }

  void _emitFailure(AppErrorModel error) {
    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        viewMode: CourseViewMode.failure,
        errorMessage: error.message,
      ),
    );
  }

  Future<void> _cancelSubscription() async {
    final subscription = _subscription;
    _subscription = null;

    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelSubscription();

    return super.close();
  }
}
