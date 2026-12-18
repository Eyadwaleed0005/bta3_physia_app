import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/student_exam_list_item_entity.dart';
import '../entities/student_exam_result_entity.dart';
import '../entities/student_exam_session_entity.dart';
import '../entities/submit_student_exam_entity.dart';

abstract interface class StudentExamsRepository {
  Stream<Either<AppErrorModel, List<StudentExamListItemEntity>>>
  streamAvailableExams({required String gradeId});

  Future<Either<AppErrorModel, StudentExamSessionEntity>> startExam({
    required String examId,
  });

  Future<Either<AppErrorModel, StudentExamSessionEntity>> resumeExam({
    required String examId,
    required String resultId,
  });

  Future<Either<AppErrorModel, StudentExamResultEntity>> submitExam({
    required SubmitStudentExamEntity submission,
  });
}
