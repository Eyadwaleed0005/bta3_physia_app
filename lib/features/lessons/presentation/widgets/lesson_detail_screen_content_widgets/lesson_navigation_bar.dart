import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonNavigationBar extends StatelessWidget {
  const LessonNavigationBar({
    super.key,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    required this.onBackToLessons,
  });

  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onBackToLessons;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            onPressed: hasPrevious ? onPrevious : onBackToLessons,
            height: 48.h,
            background: ColorPalette.panelGlass,
            foreground: ColorPalette.textLight,
            borderRadius: 24.r,
            text: hasPrevious ? 'الدرس السابق' : 'قائمة الدروس',
            textStyle: AppTextStyle.font14TextLightBoldTajawal(),
          ),
        ),
        horizontalSpace(10),
        Expanded(
          child: CustomButton(
            onPressed: hasNext ? onNext : onBackToLessons,
            height: 48.h,
            background: ColorPalette.panelGlass,
            foreground: ColorPalette.textLight,
            borderRadius: 24.r,
            text: hasNext ? 'الدرس التالي' : 'قائمة الدروس',
          ),
        ),
      ],
    );
  }
}
