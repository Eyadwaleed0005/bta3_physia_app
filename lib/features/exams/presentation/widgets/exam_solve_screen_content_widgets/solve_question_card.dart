import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/start_exam_screen_cubit.dart';
import 'package:flutter/material.dart';

class SolveQuestionCard extends StatelessWidget {
  final StartExamScreenDataState state;
  const SolveQuestionCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '${toArabicNumbers(question.degree)} درجة',
              style: AppTextStyle.font13TextSecondaryBoldTajawal(),
            ),
            const Spacer(),
            Text(
              'السؤال ${toArabicNumbers(state.currentQuestionIndex + 1)} من '
              '${toArabicNumbers(state.totalQuestionsCount)}',
              style: AppTextStyle.font13TextMutedRegularTajawal(),
            ),
          ],
        ),
        verticalSpace(14),
        Text(
          question.questionText,
          textAlign: TextAlign.end,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
      ],
    );
  }
}
