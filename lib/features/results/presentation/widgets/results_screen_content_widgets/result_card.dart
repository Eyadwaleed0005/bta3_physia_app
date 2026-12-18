import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.result, required this.onTap});

  final StudentExamResultEntity result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final score = _formatScore(result.studentObtainedScore);
    final totalScore = _formatScore(result.examTotalScore);
    final submittedDate = toArabicDigits(
      MaterialLocalizations.of(context)
          .formatCompactDate(result.examSubmittedAt.toLocal()),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'اكتملت المحاولة',
                      style: AppTextStyle.font12TextSecondaryBoldTajawal(),
                    ),
                    Text(
                      result.examName,
                      textAlign: TextAlign.right,
                      style: AppTextStyle.font18TextLightBoldTajawal(),
                    ),
                  ],
                ),
              ),
              horizontalSpace(12),
              Container(
                width: 44.w,
                height: 44.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorPalette.screenBackground,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: SvgPicture.asset(
                  AppImage().blueExam,
                  fit: BoxFit.contain,
                  width: 24.r,
                  height: 24.r,
                ),
              ),
            ],
          ),
          verticalSpace(6),
          Text(
            '$score من $totalScore • تاريخ التسليم $submittedDate',
            textAlign: TextAlign.right,
            style: AppTextStyle.font12TextMutedRegularTajawal(),
          ),
          verticalSpace(14),
          CustomButton(
            onPressed: onTap,
            height: 48.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 24.r,
            text: 'عرض النتيجة',
            textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
          ),
        ],
      ),
    );
  }

  String _formatScore(double value) {
    final num score = value == value.truncateToDouble() ? value.toInt() : value;

    return toArabicNumbers(score).replaceAll('.', '٫');
  }
}
