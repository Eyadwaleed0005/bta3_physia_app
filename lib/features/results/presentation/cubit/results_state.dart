import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_results_overview_entity.dart';
import 'package:equatable/equatable.dart';

enum ResultsViewMode { loading, empty, available, failure }

class ResultsState extends Equatable {
  const ResultsState({
    this.viewMode = ResultsViewMode.loading,
    this.overview,
    this.result,
    this.error,
  });

  final ResultsViewMode viewMode;
  final StudentExamResultsOverviewEntity? overview;
  final StudentExamResultEntity? result;
  final AppErrorModel? error;

  List<StudentExamResultEntity> get items =>
      overview?.studentExamResults ?? const [];

  int get resultsCount => items.length;
  bool get hasResults => items.isNotEmpty;

  @override
  List<Object?> get props => [viewMode, overview, result, error];
}
