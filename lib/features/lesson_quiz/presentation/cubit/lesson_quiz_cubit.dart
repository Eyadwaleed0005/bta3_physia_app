import 'dart:async';

import 'package:bta3_physia/features/lesson_quiz/domain/use_cases/get_lesson_quiz_use_case.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonQuizCubit extends Cubit<LessonQuizState> {
  LessonQuizCubit({required GetLessonQuizUseCase getLessonQuizUseCase})
    : _getLessonQuizUseCase = getLessonQuizUseCase,
      super(const LessonQuizState());

  final GetLessonQuizUseCase _getLessonQuizUseCase;

  LessonQuizArgs? _args;
  Timer? _gradingTimer;
  bool _isLoading = false;

  Future<void> load({required LessonQuizArgs args}) async {
    if (isClosed || _isLoading) {
      return;
    }

    _args = args;
    _isLoading = true;
    _gradingTimer?.cancel();

    emit(
      LessonQuizState(
        examTitle: args.lessonTitle,
        lessonId: args.lessonId,
        viewMode: LessonQuizViewMode.starting,
      ),
    );

    try {
      final result = await _getLessonQuizUseCase(lessonId: args.lessonId);

      if (isClosed) {
        return;
      }

      result.fold(
        (error) => emit(
          LessonQuizState(
            examTitle: args.lessonTitle,
            lessonId: args.lessonId,
            viewMode: LessonQuizViewMode.failure,
            errorMessage: error.message,
          ),
        ),
        (questions) {
          if (questions.isEmpty) {
            emit(
              LessonQuizState(
                examTitle: args.lessonTitle,
                lessonId: args.lessonId,
                viewMode: LessonQuizViewMode.empty,
              ),
            );
            return;
          }

          emit(
            LessonQuizState(
              examTitle: args.lessonTitle,
              lessonId: args.lessonId,
              viewMode: LessonQuizViewMode.solving,
              questions: questions,
            ),
          );
        },
      );
    } finally {
      _isLoading = false;
    }
  }

  void selectAnswer(int choiceIndex) {
    if (isClosed || state.viewMode != LessonQuizViewMode.solving) {
      return;
    }

    final question = state.currentQuestion;

    if (question == null ||
        choiceIndex < 0 ||
        choiceIndex >= question.choices.length) {
      return;
    }

    final updatedChoices = Map<String, int>.from(state.selectedChoices)
      ..[question.questionId] = choiceIndex;

    emit(state.copyWith(selectedChoices: updatedChoices));
  }

  void nextQuestion() {
    if (isClosed ||
        state.viewMode != LessonQuizViewMode.solving ||
        state.isLastQuestion ||
        !state.isCurrentQuestionAnswered) {
      return;
    }

    emit(state.copyWith(currentIndex: state.currentIndex + 1));
  }

  void previousQuestion() {
    if (isClosed || state.viewMode != LessonQuizViewMode.solving) {
      return;
    }

    if (state.isFirstQuestion) {
      return;
    }

    emit(state.copyWith(currentIndex: state.currentIndex - 1));
  }

  void submit() {
    if (isClosed ||
        state.viewMode != LessonQuizViewMode.solving ||
        state.totalQuestions == 0) {
      return;
    }

    _gradingTimer?.cancel();
    emit(state.copyWith(viewMode: LessonQuizViewMode.grading));

    _gradingTimer = Timer(Duration(milliseconds: 900), () {
      if (isClosed) {
        return;
      }

      final args = _args;

      if (args == null) {
        return;
      }

      final result = args.toResult(
        questions: state.questions,
        selectedChoices: Map<String, int>.unmodifiable(state.selectedChoices),
        submittedAt: DateTime.now(),
      );

      emit(
        state.copyWith(viewMode: LessonQuizViewMode.submitted, result: result),
      );
    });
  }

  void retry() {
    final args = _args;

    if (args == null) {
      return;
    }

    unawaited(load(args: args));
  }

  void refresh() => retry();

  @override
  Future<void> close() async {
    _gradingTimer?.cancel();

    return super.close();
  }
}
