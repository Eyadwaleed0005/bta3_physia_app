import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    this.subtitle = 'هل أنت مستعد لتعلّم الفيزياء؟',
    this.unreadNotificationsCount = 0,
    this.onNotificationTap,
  });

  final String userName;
  final String subtitle;
  final int unreadNotificationsCount;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = unreadNotificationsCount > 99
        ? '99+'
        : '$unreadNotificationsCount';

    return Row(
      children: [
        Badge(
          isLabelVisible: unreadNotificationsCount > 0,
          backgroundColor: ColorPalette.accent,
          largeSize: 18.r,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          alignment: Alignment.topRight,
          offset: Offset(3.w, -2.h),
          label: Text(
            badgeLabel,
            textDirection: TextDirection.ltr,
            style: AppTextStyle.font11TextPrimaryBoldTajawal(),
          ),
          child: Material(
            color: ColorPalette.fieldFill,
            borderRadius: BorderRadius.circular(16.r),
            child: SizedBox(
              width: 44.w,
              height: 44.h,
              child: IconButton(
                tooltip: unreadNotificationsCount > 0
                    ? 'الإشعارات، $unreadNotificationsCount غير مقروءة'
                    : 'الإشعارات',
                onPressed:
                    onNotificationTap ??
                    () =>
                        Navigator.of(context)
                            .pushNamed(RouteNames.notificationsScreen),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  size: 24.r,
                  color: ColorPalette.cream50,
                ),
              ),
            ),
          ),
        ),
        horizontalSpace(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                userName,
                style: AppTextStyle.font22TextLightBoldTajawal(),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: AppTextStyle.font14TextMutedRegularTajawal(),
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
        horizontalSpace(12),
        SvgPicture.asset(
          AppImage().wordMark,
          fit: BoxFit.contain,
          width: 56.w,
          height: 35.h,
        ),
      ],
    );
  }
}
