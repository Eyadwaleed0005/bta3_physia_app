import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonDetailsFailureState extends StatelessWidget {
  const LessonDetailsFailureState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: 16.h),
      child: AppNoticeCard(
        icon: Icons.error_outline_rounded,
        title: 'تعذّر تحميل الدرس',
        message: message,
        footer: CustomButton(
          onPressed: onRetry,
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          text: 'إعادة المحاولة',
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
      ),
    );
  }
}
