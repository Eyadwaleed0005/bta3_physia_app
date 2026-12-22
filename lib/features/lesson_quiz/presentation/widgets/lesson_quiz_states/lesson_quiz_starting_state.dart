import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/widgets/custom_button.dart' show CustomButton;

class LessonQuizStartingState extends StatelessWidget {
  final bool isLoading;

  const LessonQuizStartingState({super.key, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      svgPath: AppImage().blueExam,
      title: 'جارٍ بدء المحاولة',
      message: 'نحجز محاولتك ونثبت وقت بدايتها. يتطلب البدء اتصالًا بالإنترنت.',
      footer: CustomButton(
        onPressed: () {},
        isLoading: isLoading,
        titleForRefreash: 'جارٍ البدء',
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        text: 'جارٍ البدء',
        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
      ),
    );
  }
}
