import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CoursesEmptyState extends StatelessWidget {
  const CoursesEmptyState({
    super.key,
    required this.onRefreshPressed,
    this.title,
    this.message,
    this.image,
  });

  final VoidCallback onRefreshPressed;
  final String? title;
  final String? message;
  final String? image;

  @override
  Widget build(BuildContext context) {
    return AppNoticeCard(
      svgPath: image ?? AppImage().graduation,
      title: title ?? 'لا توجد كورسات متاحة',
      message: message ?? 'ستظهر هنا الكورسات المنشورة لصفّك بمجرد إضافتها.',
      footer: CustomButton(
        onPressed: onRefreshPressed,
        height: 48.h,
        background: ColorPalette.accent,
        foreground: ColorPalette.textPrimary,
        borderRadius: 24.r,
        text: 'تحديث',
        textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
      ),
    );
  }
}
