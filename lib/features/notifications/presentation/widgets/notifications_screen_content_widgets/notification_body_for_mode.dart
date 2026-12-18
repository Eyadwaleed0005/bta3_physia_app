import 'dart:async';

import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notification_states/notifications_empty_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notification_states/notifications_failure_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notification_states/notifications_loading_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notification_states/notifications_permission_state.dart';
import 'package:bta3_physia/features/notifications/presentation/widgets/notification_states/notifications_unavailable_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../helpers/notification_date_grouping.dart';
import 'notification_item_card.dart';

class NotificationBodyForMode extends StatelessWidget {
  const NotificationBodyForMode({super.key, required this.state});

  final NotificationsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();

    return switch (state.viewMode) {
      NotificationsViewMode.loading => _withTopPadding(
        const NotificationsLoadingState(),
      ),
      NotificationsViewMode.empty => _withTopPadding(
        NotificationsEmptyState(onRefreshPressed: cubit.refresh),
      ),
      NotificationsViewMode.permission => _withTopPadding(
        NotificationsPermissionState(
          onAllowPressed: () async {
            await cubit.initialize();
            if (context.mounted) await cubit.refresh();
          },
          onNotNowPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      NotificationsViewMode.failure => _withTopPadding(
        NotificationsFailureState(
          subtitle:
              state.error?.message ?? 'تعذّر تحميل الإشعارات. حاول مرة تانية.',
          onRetryPressed: cubit.refresh,
          onReturnHomePressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      NotificationsViewMode.unavailable => _withTopPadding(
        NotificationsUnavailableState(onReturnPressed: cubit.refresh),
      ),
      NotificationsViewMode.list => _buildList(cubit),
    };
  }

  Widget _buildList(NotificationsCubit cubit) {
    final groups = groupNotificationsByDate(state.filteredItems);
    final unreadOnly = state.filter == NotificationFilter.unreadOnly;
    final actionError = state.actionError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (actionError != null) ...[
          Text(
            actionError.message,
            textAlign: TextAlign.center,
            style: AppTextStyle.font14TextMutedRegularTajawal().copyWith(
              color: ColorPalette.wine200,
            ),
          ),
          verticalSpace(12),
        ],
        if (groups.isEmpty)
          _withTopPadding(
            NotificationsEmptyState(
              title: unreadOnly
                  ? 'لا توجد إشعارات غير مقروءة'
                  : 'لا توجد إشعارات حاليًا',
              subtitle: unreadOnly
                  ? 'أنت مطّلع على كل الإشعارات.'
                  : 'أي إشعار جديد هيظهر هنا.',
              onRefreshPressed: cubit.refresh,
            ),
          ),
        for (final section in groups.entries) ...[
          Text(
            section.key.title,
            textAlign: TextAlign.right,
            style: AppTextStyle.font16TextLightBoldTajawal(),
          ),
          verticalSpace(10),
          for (final item in section.value)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: NotificationItemCard(
                item: item,
                onTap: () {
                  if (!item.isRead) {
                    unawaited(cubit.markItemAsRead(item.notification.eventId));
                  }

                  cubit.openNotification(item.notification);
                },
              ),
            ),
          verticalSpace(4),
        ],
      ],
    );
  }

  Widget _withTopPadding(Widget child) {
    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: child,
    );
  }
}
