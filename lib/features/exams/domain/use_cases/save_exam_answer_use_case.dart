import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../repositories/exam_attempt_cache_repository.dart';

class SaveExamAnswerUseCase {
  const SaveExamAnswerUseCase({required ExamAttemptCacheRepository repository})
    : _repository = repository;

  final ExamAttemptCacheRepository _repository;

  Future<Either<AppErrorModel, Unit>> call({
    required String resultId,
    required String questionId,
    required int? selectedChoiceIndex,
  }) {
    return _repository.saveAnswer(
      resultId: resultId,
      questionId: questionId,
      selectedChoiceIndex: selectedChoiceIndex,
    );
  }
}
