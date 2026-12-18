import 'package:equatable/equatable.dart';

import 'student_exam_result_entity.dart';

class StudentExamResultsOverviewEntity extends Equatable {
  StudentExamResultsOverviewEntity({
    required List<StudentExamResultEntity> studentExamResults,
  }) : studentExamResults = List.unmodifiable(studentExamResults);

  final List<StudentExamResultEntity> studentExamResults;

  int get completedExamsCount =>
      studentExamResults.map((result) => result.examId).toSet().length;

  double get highestResultPercentage {
    if (studentExamResults.isEmpty) return 0;

    return studentExamResults
        .map((result) => result.resultPercentage)
        .reduce((highest, current) => current > highest ? current : highest);
  }

  double get averageResultPercentage {
    if (studentExamResults.isEmpty) return 0;

    final total = studentExamResults.fold<double>(
      0,
      (sum, result) => sum + result.resultPercentage,
    );

    return total / studentExamResults.length;
  }

  @override
  List<Object?> get props => [studentExamResults];
}
