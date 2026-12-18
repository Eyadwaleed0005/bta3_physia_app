import 'package:bta3_physia/features/results/data/models/student_exam_results_overview_model.dart';

abstract interface class StudentExamResultsRemoteDataSource {
  Future<StudentExamResultsOverviewModel> getMyResults();
}
