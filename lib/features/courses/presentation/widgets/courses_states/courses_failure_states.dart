import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CoursesFailureState extends StatelessWidget {
  const CoursesFailureState({
    super.key,
    required this.onRetryPressed,
    this.title,
    this.message,
  });

  final VoidCallback onRetryPressed;
  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      svgPath: AppImage().blueBook,
      title: title ?? 'تعذّر تحميل الكورسات',
      message: message ?? 'تحقق من اتصالك ثم أعد المحاولة.',
      footer: CustomButton(
        onPressed: onRetryPressed,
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
