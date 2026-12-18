import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/student_exam_results_overview_entity.dart';

abstract interface class ResultsRepository {
  Future<Either<AppErrorModel, StudentExamResultsOverviewEntity>>
  getMyResults();
}
