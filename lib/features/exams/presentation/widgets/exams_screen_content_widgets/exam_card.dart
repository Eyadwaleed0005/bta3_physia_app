import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_list_item_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ExamCard extends StatelessWidget {
  const ExamCard({
    super.key,
    required this.item,
    this.onStart,
    this.isOpening = false,
  });

  final StudentExamListItemEntity item;
  final VoidCallback? onStart;
  final bool isOpening;

  @override
  Widget build(BuildContext context) {
    final exam = item.exam;
    final hasAttempt = item.attempt != null;
    final canOpen = !item.shouldBeHidden && (item.canStart || hasAttempt);

    final buttonText = isOpening
        ? 'جارٍ فتح الامتحان…'
        : hasAttempt
        ? 'استكمال الامتحان'
        : 'ابدأ الامتحان';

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
                      hasAttempt ? 'محاولة محفوظة' : 'متاح الآن',
                      style: AppTextStyle.font12TextSecondaryBoldTajawal(),
                    ),
                    Text(
                      exam.examName,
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
            '${toArabicNumbers(exam.questionCount)} أسئلة • '
            '${toArabicNumbers(exam.totalScore)} درجات • '
            '${toArabicNumbers(exam.durationMinutes)} دقيقة',
            style: AppTextStyle.font12TextMutedRegularTajawal(),
          ),
          verticalSpace(14),
          CustomButton(
            onPressed: canOpen && !isOpening ? onStart : null,
            height: 48.h,
            background: ColorPalette.accent,
            foreground: ColorPalette.textPrimary,
            borderRadius: 24.r,
            text: buttonText,
            textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
          ),
        ],
      ),
    );
  }
}
