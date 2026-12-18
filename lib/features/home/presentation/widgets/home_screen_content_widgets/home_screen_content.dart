import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/widgets/custom_refresh_indicator.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_state.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'build_home_body_for_mode.dart';
import 'home_grade_bar.dart';
import 'home_header.dart';

class HomeScreenContent extends StatelessWidget {
  const HomeScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      onRefresh: () => context.read<HomeCubit>().refresh(),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocSelector<NotificationsCubit, NotificationsState, int>(
                  selector: (state) => state.unreadCount,
                  builder: (context, unreadCount) {
                    return HomeHeader(
                      userName: state.studentName ?? '',
                      unreadNotificationsCount: unreadCount,
                      onNotificationTap: () {
                        Navigator.of(context)
                            .pushNamed(RouteNames.notificationsScreen);
                      },
                    );
                  },
                ),
                verticalSpace(14),
                HomeGradeBar(grade: state.gradeName ?? ''),
                verticalSpace(16),
                BuildHomeBodyForMode(state: state),
                verticalSpace(90),
              ],
            ),
          );
        },
      ),
    );
  }
}
