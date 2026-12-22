import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizSubmittedState extends StatelessWidget {
  final VoidCallback onResultPressed;

  const LessonQuizSubmittedState({super.key, required this.onResultPressed});

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      icon: Icons.check_circle_outline_rounded,
      title: 'تم تسليم الامتحان',
      message:
          'اكتملت الإجابة عن جميع الأسئلة. '
          'اضغط على «عرض النتائج» لمعرفة درجتك ومراجعة إجاباتك.',
      footer: CustomButton(
        onPressed: onResultPressed,
        isLoading: false,
        titleForRefreash: 'جارٍ التحميل',
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        text: 'عرض النتائج',
        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
      ),
    );
  }
}
