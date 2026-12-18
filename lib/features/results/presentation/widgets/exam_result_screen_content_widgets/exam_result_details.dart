import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/results/presentation/widgets/exam_result_screen_content_widgets/exam_result_score_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamResultDetails extends StatelessWidget {
  const ExamResultDetails({
    super.key,
    required this.result,
    required this.onReturnPressed,
  });

  final StudentExamResultEntity result;
  final VoidCallback onReturnPressed;

  @override
  Widget build(BuildContext context) {
    final score = _formatScore(result.studentObtainedScore);
    final totalScore = _formatScore(result.examTotalScore);
    final submittedDate = toArabicDigits(
      MaterialLocalizations.of(context)
          .formatCompactDate(result.examSubmittedAt.toLocal()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          result.examName,
          textAlign: TextAlign.right,
          style: AppTextStyle.font18TextLightBoldTajawal(),
        ),
        verticalSpace(24),
        ExamResultScoreSummary(scoreLabel: '$score من $totalScore'),
        verticalSpace(24),
        Text(
          'اكتملت محاولتك',
          textAlign: TextAlign.center,
          style: AppTextStyle.font16TextHighlightBoldTajawal(),
        ),
        verticalSpace(8),
        Text(
          'تاريخ التسليم $submittedDate',
          textAlign: TextAlign.center,
          style: AppTextStyle.font14TextMutedRegularTajawal(),
        ),
        verticalSpace(24),
        InkWell(
          onTap: onReturnPressed,
          borderRadius: BorderRadius.circular(21.r),
          child: Container(
            height: 42.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColorPalette.fieldFill,
              borderRadius: BorderRadius.circular(21.r),
              border: Border.all(color: ColorPalette.borderWarm),
            ),
            child: Text(
              'العودة إلى النتائج',
              style: AppTextStyle.font14TextLightBoldTajawal(),
            ),
          ),
        ),
      ],
    );
  }

  String _formatScore(double value) {
    final num score = value == value.truncateToDouble() ? value.toInt() : value;

    return toArabicNumbers(score).replaceAll('.', '٫');
  }
}
