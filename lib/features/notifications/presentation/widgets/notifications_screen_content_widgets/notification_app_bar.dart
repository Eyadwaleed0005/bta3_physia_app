import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationAppBar extends StatelessWidget {
  const NotificationAppBar({super.key, required this.isPermission});

  final bool isPermission;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            final navigator = Navigator.of(context);

            if (navigator.canPop()) {
              navigator.pop();
            } else {
              navigator.pushReplacementNamed(RouteNames.mainNavigationScreen);
            }
          },
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            width: 44.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: ColorPalette.fieldFill,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: Icon(
                Icons.arrow_back_ios_rounded,
                size: 18.r,
                color: ColorPalette.teal200,
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isPermission ? 'تنبيهات الجهاز' : 'الإشعارات',
              style: AppTextStyle.font22TextLightBoldTajawal(),
            ),
            Text(
              isPermission ? 'إذن الإشعارات' : 'إشعارات صفّك',
              style: AppTextStyle.font13TextMutedRegularTajawal(),
            ),
          ],
        ),
      ],
    );
  }
}
