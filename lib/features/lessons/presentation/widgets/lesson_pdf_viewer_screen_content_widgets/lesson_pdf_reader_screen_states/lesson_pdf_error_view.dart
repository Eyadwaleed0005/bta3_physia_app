import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_pdf_viewer_screen_content_widgets/lesson_pdf_state_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonPdfErrorView extends StatelessWidget {
  const LessonPdfErrorView({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  final String errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return LessonPdfStateLayout(
      child: AppNoticeCard(
        icon: Icons.error_outline_rounded,
        title: 'تعذّر فتح الملف',
        message: errorMessage,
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
