import 'package:bta3_physia/core/helper/duration_label_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../cubit/start_exam_screen_cubit.dart';
import '../exams_states/exams_confirm_submission_state.dart';
import '../exams_states/exams_grading_state.dart';
import '../exams_states/exams_starting_state.dart';
import 'solve_bottom_bar.dart';
import 'solve_option_tile.dart';
import 'solve_progress_band.dart';
import 'solve_question_card.dart';
import 'solve_timer_strip.dart';

class ExamSolveBodyForMode extends StatefulWidget {
  const ExamSolveBodyForMode({super.key, required this.state});

  final StartExamScreenState state;

  @override
  State<ExamSolveBodyForMode> createState() => _ExamSolveBodyForModeState();
}

class _ExamSolveBodyForModeState extends State<ExamSolveBodyForMode> {
  bool _confirming = false;

  @override
  void didUpdateWidget(covariant ExamSolveBodyForMode oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = widget.state;
    final previous = oldWidget.state;

    if (current is! StartExamScreenReady ||
        previous is! StartExamScreenDataState ||
        current.session.attempt.resultId != previous.session.attempt.resultId) {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StartExamScreenCubit>();

    return switch (widget.state) {
      StartExamScreenInitial() || StartExamScreenLoading() =>
        const _SolveScrollable(child: ExamsStartingState()),
      StartExamScreenSubmitting() || StartExamScreenResultReady() =>
        const _SolveScrollable(child: ExamsGradingState()),
      StartExamScreenFailure(:final error) => _feedback(
        message: error.message,
        onRetry: cubit.retryLoading,
      ),
      StartExamScreenActionFailure(:final error, isSubmissionFailure: true) =>
        _feedback(
          message: error.message,
          onRetry: _retrySubmission(cubit),
          showBack: true,
        ),
      final StartExamScreenDataState data => _buildQuestionState(cubit, data),
    };
  }

  VoidCallback? _retrySubmission(StartExamScreenCubit cubit) {
    final current = widget.state;
    if (current is! StartExamScreenDataState ||
        current.cachedAttempt.isSubmissionStopped) {
      return null;
    }

    return () => cubit.submitExam(
      isAutomatic: current.isTimeExpired || current.cachedAttempt.isTimeExpired,
    );
  }

  Widget _buildQuestionState(
    StartExamScreenCubit cubit,
    StartExamScreenDataState data,
  ) {
    final attempt = data.cachedAttempt;

    if (attempt.isSubmissionStopped) {
      return _feedback(
        message: attempt.submissionStopMessage ?? 'تعذّر تسليم المحاولة.',
        showBack: true,
      );
    }

    if (attempt.isPendingSubmission) {
      return _feedback(
        message: 'إجاباتك محفوظة والمحاولة في انتظار التسليم.',
        onRetry: _retrySubmission(cubit),
        showBack: true,
      );
    }

    if (_confirming && !data.isTimeExpired) {
      return _SolveScrollable(
        child: ExamsConfirmSubmissionState(
          countQuestions: attempt.unansweredQuestionsCount.toString(),
          remainingTime: formatRemainingTime(data.remainingDuration),
          onConfirmPressed: () {
            setState(() => _confirming = false);
            cubit.submitExam(isAutomatic: false);
          },
          onReturnPressed: () => setState(() => _confirming = false),
        ),
      );
    }

    final question = data.currentQuestion;
    final choice = data.selectedChoiceIndexFor(question.questionId);
    final current = widget.state;

    return Column(
      children: [
        SolveTimerStrip(remainingDuration: data.remainingDuration),
        verticalSpace(12),
        SolveProgressBand(state: data, onQuestionTap: cubit.changeQuestion),
        verticalSpace(16),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(question.questionId),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (current is StartExamScreenActionFailure) ...[
                  Text(
                    current.error.message,
                    textAlign: TextAlign.end,
                    style: AppTextStyle.font14TextMutedRegularTajawal(),
                  ),
                  verticalSpace(12),
                ],
                SolveQuestionCard(state: data),
                verticalSpace(16),
                for (
                  var index = 0;
                  index < question.choices.length;
                  index++
                ) ...[
                  if (index != 0) verticalSpace(10),
                  SolveOptionTile(
                    index: index,
                    text: question.choices[index],
                    isSelected: choice == index,
                    onTap: () => cubit.saveAnswer(
                      questionId: question.questionId,
                      selectedChoiceIndex: index,
                    ),
                  ),
                ],
                verticalSpace(12),
              ],
            ),
          ),
        ),
        verticalSpace(16),
        SolveBottomBar(
          isFirstQuestion: data.isFirstQuestion,
          isLastQuestion: data.isLastQuestion,
          onPreviousPressed: () =>
              cubit.changeQuestion(data.currentQuestionIndex - 1),
          onNextPressed: () =>
              cubit.changeQuestion(data.currentQuestionIndex + 1),
          onSubmitPressed: () {
            if (!data.isTimeExpired) setState(() => _confirming = true);
          },
        ),
      ],
    );
  }

  Widget _feedback({
    required String message,
    VoidCallback? onRetry,
    bool showBack = false,
  }) {
    return _SolveScrollable(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            textAlign: TextAlign.end,
            style: AppTextStyle.font14TextMutedRegularTajawal(),
          ),
          if (onRetry != null) ...[
            verticalSpace(12),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
          if (showBack)
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('العودة إلى الامتحانات'),
            ),
        ],
      ),
    );
  }
}

class _SolveScrollable extends StatelessWidget {
  const _SolveScrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(top: 8.h),
      child: child,
    );
  }
}
