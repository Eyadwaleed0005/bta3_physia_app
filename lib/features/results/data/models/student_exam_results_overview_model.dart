import '../../domain/entities/student_exam_results_overview_entity.dart';
import 'student_exam_result_model.dart';

class StudentExamResultsOverviewModel extends StudentExamResultsOverviewEntity {
  StudentExamResultsOverviewModel({
    required List<StudentExamResultModel> studentExamResults,
  }) : super(studentExamResults: studentExamResults);
}
