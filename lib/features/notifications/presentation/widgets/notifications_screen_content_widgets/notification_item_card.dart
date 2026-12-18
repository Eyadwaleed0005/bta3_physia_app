import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/notifications/domain/entities/app_notification_type.dart';
import 'package:bta3_physia/features/notifications/domain/entities/notification_inbox_item_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../helpers/notification_date_grouping.dart';

class NotificationItemCard extends StatelessWidget {
  const NotificationItemCard({super.key, required this.item, this.onTap});

  final NotificationInboxItemEntity item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final notification = item.notification;
    final localizations = MaterialLocalizations.of(context);
    final createdAt = item.createdAt.toLocal();

    final date = localizations.formatCompactDate(createdAt);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(createdAt),
    );
    final dateTimeLabel = toArabicDigits('$date • $time');
    final ageLabel = formatNotificationAge(createdAt);
    final metadataStyle = AppTextStyle.font12TextSecondaryRegularTajawal();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: item.isRead
                ? ColorPalette.fieldFill
                : ColorPalette.panelGlass,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              if (!item.isRead)
                Container(
                  width: 8.w,
                  height: 8.h,
                  margin: EdgeInsets.only(top: 6.h, right: 8.w),
                  decoration: const BoxDecoration(
                    color: ColorPalette.accent,
                    shape: BoxShape.circle,
                  ),
                )
              else
                horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      notification.title,
                      style: AppTextStyle.font16TextLightBoldTajawal(),
                      textAlign: TextAlign.right,
                    ),
                    verticalSpace(4),
                    Text(
                      notification.body,
                      style: AppTextStyle.font13TextMutedRegularTajawal(),
                      textAlign: TextAlign.right,
                    ),
                    verticalSpace(6),
                    Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Expanded(
                          child: Text(
                            dateTimeLabel,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.left,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: metadataStyle,
                          ),
                        ),
                        horizontalSpace(8),
                        Text(
                          ageLabel,
                          textDirection: TextDirection.rtl,
                          style: metadataStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              horizontalSpace(12),
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: item.isRead
                      ? ColorPalette.panelGlass
                      : ColorPalette.fieldFill,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(child: _buildIcon(notification.type)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(AppNotificationType type) {
    final images = AppImage();
    final path = switch (type) {
      AppNotificationType.course => images.blueBook,
      AppNotificationType.liveSession => images.blueLive,
      AppNotificationType.exam => images.category,
      AppNotificationType.unknown => null,
    };

    if (path == null) {
      return Icon(
        Icons.notifications_none_rounded,
        size: 24.r,
        color: ColorPalette.teal200,
      );
    }

    return SvgPicture.asset(path, width: 24.r, height: 24.r);
  }
}
