import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_state.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_screen_content_widgets/lesson_quiz_bottom_bar.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_screen_content_widgets/lesson_quiz_option_tile.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_screen_content_widgets/lesson_quiz_question_card.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_states/lesson_quiz_empty_state.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_states/lesson_quiz_failure_state.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_states/lesson_quiz_grading_state.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_states/lesson_quiz_starting_state.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/widgets/lesson_quiz_states/lesson_quiz_submitted_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonQuizBodyForMode extends StatelessWidget {
  final LessonQuizState state;

  const LessonQuizBodyForMode({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LessonQuizCubit>();

    switch (state.viewMode) {
      case LessonQuizViewMode.starting:
        return LessonQuizStartingState();

      case LessonQuizViewMode.solving:
        return _buildSolvingBody(context, cubit);

      case LessonQuizViewMode.grading:
        return LessonQuizGradingState();

      case LessonQuizViewMode.failure:
        return LessonQuizFailureState(onRetryPressed: cubit.retry);

      case LessonQuizViewMode.empty:
        return LessonQuizEmptyState(onRefreshPressed: cubit.refresh);

      case LessonQuizViewMode.submitted:
        return LessonQuizSubmittedState(
          onResultPressed: () {
            final result = state.result;
            if (result == null) return;

            Navigator.of(context).pushReplacementNamed(
              RouteNames.lessonQuizResultScreen,
              arguments: result,
            );
          },
        );
    }
  }

  Widget _buildSolvingBody(BuildContext context, LessonQuizCubit cubit) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            verticalSpace(16),
            LessonQuizQuestionCard(state: state),
            verticalSpace(16),
            for (int index = 0; index < question.choices.length; index++) ...[
              if (index != 0) verticalSpace(10),
              LessonQuizOptionTile(
                index: index,
                text: question.choices[index],
                isSelected: state.currentSelectedChoice == index,
                onTap: () => cubit.selectAnswer(index),
              ),
            ],
          ],
        ),
        verticalSpace(16),

        LessonQuizBottomBar(
          isFirstQuestion: state.isFirstQuestion,
          isLastQuestion: state.isLastQuestion,
          onBackToLessonPressed: () => Navigator.of(context).pop(),
          onPreviousPressed: cubit.previousQuestion,
          onNextPressed: cubit.nextQuestion,
          onSubmitPressed: cubit.submit,
          isCurrentQuestionAnswered: state.isCurrentQuestionAnswered,
        ),
        verticalSpace(16),
      ],
    );
  }
}
