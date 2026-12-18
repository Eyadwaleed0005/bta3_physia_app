import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/student_exam_list_item_entity.dart';
import '../repositories/student_exams_repository.dart';

class StreamAvailableExamsUseCase {
  const StreamAvailableExamsUseCase({
    required StudentExamsRepository repository,
  }) : _repository = repository;

  final StudentExamsRepository _repository;

  Stream<Either<AppErrorModel, List<StudentExamListItemEntity>>> call({
    required String gradeId,
  }) {
    return _repository.streamAvailableExams(gradeId: gradeId);
  }
}
