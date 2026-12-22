import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonDetailsLoadingState extends StatelessWidget {
  const LessonDetailsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: 16.h),
      child: AppNoticeCard(
        icon: Icons.menu_book_rounded,
        title: 'جارٍ تحميل الدرس',
        message: 'نحضّر لك محتوى الدرس، انتظر قليلًا.',
        footer: CustomButton(
          onPressed: () {},
          isLoading: true,
          titleForRefreash: 'جارٍ التحميل',
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          text: 'جارٍ التحميل',
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
      ),
    );
  }
}
