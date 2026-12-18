import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/results/domain/repository/results_repository.dart';
import 'package:dartz/dartz.dart';

import '../entities/student_exam_results_overview_entity.dart';

class GetMyResultsUseCase {
  const GetMyResultsUseCase(this._repository);

  final ResultsRepository _repository;

  Future<Either<AppErrorModel, StudentExamResultsOverviewEntity>> call() {
    return _repository.getMyResults();
  }
}
