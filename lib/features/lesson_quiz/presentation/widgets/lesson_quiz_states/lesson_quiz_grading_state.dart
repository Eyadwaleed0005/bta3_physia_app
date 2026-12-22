import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizGradingState extends StatelessWidget {
  final bool isLoading;

  const LessonQuizGradingState({super.key, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      svgPath: AppImage().blueExam,
      title: 'جارٍ تصحيح الامتحان',
      message: 'استُلمت إجاباتك. ستظهر النتيجة بعد اكتمال التصحيح.',
      footer: CustomButton(
        onPressed: () {},
        isLoading: isLoading,
        titleForRefreash: 'جارٍ التصحيح',
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        text: 'جارٍ التصحيح',
        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
      ),
    );
  }
}
