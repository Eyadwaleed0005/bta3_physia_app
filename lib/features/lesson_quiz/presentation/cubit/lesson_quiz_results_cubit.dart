import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_result_entity.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_results_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonQuizResultsCubit extends Cubit<LessonQuizResultsState> {
  LessonQuizResultsCubit() : super(const LessonQuizResultsState());

  void load(LessonQuizResultEntity result) {
    emit(state.copyWith(result: result));
  }
}
