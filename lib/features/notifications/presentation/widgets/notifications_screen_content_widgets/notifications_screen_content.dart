import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notifications_screen_content_widgets/notification_app_bar.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notifications_screen_content_widgets/notification_body_for_mode.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notifications_screen_content_widgets/notification_filter_tabs.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notifications_screen_content_widgets/notification_sub_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsScreenContent extends StatelessWidget {
  const NotificationsScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final isPermissionState =
            state.viewMode == NotificationsViewMode.permission;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NotificationAppBar(isPermission: isPermissionState),
              verticalSpace(16),
              if (state.serviceError != null) ...[
                Text(
                  state.serviceError!.message,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.font14TextMutedRegularTajawal()
                      .copyWith(color: ColorPalette.wine200),
                ),
                verticalSpace(16),
              ],
              if (state.viewMode == NotificationsViewMode.list) ...[
                NotificationFilterTabs(state: state),
                verticalSpace(14),
                NotificationSubHeader(state: state),
                verticalSpace(14),
              ],
              NotificationBodyForMode(state: state),
            ],
          ),
        );
      },
    );
  }
}
