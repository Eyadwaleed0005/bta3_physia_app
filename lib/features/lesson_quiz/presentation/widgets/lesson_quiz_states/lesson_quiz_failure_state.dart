import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonQuizFailureState extends StatelessWidget {
  final VoidCallback onRetryPressed;

  const LessonQuizFailureState({super.key, required this.onRetryPressed});

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      svgPath: AppImage().blueExam,
      title: 'تعذّر تحميل التدريب',
      message: 'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.',
      footer: CustomButton(
        onPressed: onRetryPressed,
        isLoading: false,
        titleForRefreash: 'جارٍ التحميل',
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        text: 'إعادة المحاولة',
        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
      ),
    );
  }
}
