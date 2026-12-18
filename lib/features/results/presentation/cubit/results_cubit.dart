import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_results_overview_entity.dart';
import 'package:bta3_physia/features/results/domain/use_cases/get_my_results_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit({required this._getMyResults}) : super(const ResultsState());

  final GetMyResultsUseCase _getMyResults;
  int _requestId = 0;

  Future<void> refresh() async {
    if (isClosed) return;

    final requestId = ++_requestId;
    emit(const ResultsState());

    final Either<AppErrorModel, StudentExamResultsOverviewEntity> response =
        await _getMyResults();

    if (isClosed || requestId != _requestId) return;

    response.fold<void>(
      (error) =>
          emit(ResultsState(viewMode: ResultsViewMode.failure, error: error)),
      (overview) => emit(
        ResultsState(
          viewMode: overview.studentExamResults.isEmpty
              ? ResultsViewMode.empty
              : ResultsViewMode.available,
          overview: overview,
        ),
      ),
    );
  }

  Future<void> retry() => refresh();

  void load(StudentExamResultEntity result) {
    if (isClosed) return;

    _requestId++;
    emit(
      ResultsState(
        viewMode: ResultsViewMode.available,
        overview: state.overview,
        result: result,
      ),
    );
  }

  void retryResult() {
    final result = state.result;

    if (result == null) {
      markFailure();
      return;
    }

    load(result);
  }

  void markFailure() {
    if (isClosed) return;

    _requestId++;
    emit(const ResultsState(viewMode: ResultsViewMode.failure));
  }
}
