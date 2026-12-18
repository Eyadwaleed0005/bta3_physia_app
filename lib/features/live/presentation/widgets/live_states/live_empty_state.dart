import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LiveEmptyState extends StatelessWidget {
  const LiveEmptyState({
    super.key,
    this.title = 'لا يوجد بث مباشر حاليًا',
    this.subtitle = 'سيظهر البث الخاص بصفّك هنا عند بدئه.',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            AppImage().liveEmpty,
            width: 64.r,
            height: 64.r,
            fit: BoxFit.contain,
          ),
          verticalSpace(14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyle.font20TextLightBoldTajawal(),
          ),
          verticalSpace(8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyle.font14TextMutedRegularTajawal(),
          ),
        ],
      ),
    );
  }
}
