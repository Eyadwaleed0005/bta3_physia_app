import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/launch_url.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/features/home/domain/entities/home_entity.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia/features/main_navigation/presentation/cubit/bottom_navigation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../home_quick_actions_widgets/home_quick_actions.dart';
import '../home_states/home_loading_state.dart';
import 'home_course_section.dart';
import 'home_live_card.dart';

class BuildFullContent extends StatelessWidget {
  const BuildFullContent({super.key, required this.data});

  final HomeEntity? data;

  @override
  Widget build(BuildContext context) {
    final isLoading = data == null;
    final liveSession = data?.liveSession;
    final navigationCubit = context.read<BottomNavigationCubit?>();

    void openCourses() {
      navigationCubit?.changeIndex(1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLoading) ...[
          const HomeLoadingState.liveCard(),
          verticalSpace(16),
        ] else if (liveSession != null) ...[
          HomeLiveCard(
            title: liveSession.title ?? 'بث مباشر',
            instructor: 'مع مستر جمال',
            onJoinPressed: () {
              UrlLauncherHelper.launchSessionUrl(
                liveSession.joinUrl.toString(),
              );
            },
            onOpenExternalPressed: () {
              UrlLauncherHelper.launchSessionUrl(
                liveSession.joinUrl.toString(),
              );
            },
          ),
          verticalSpace(16),
        ],
        HomeQuickActions(
          onCoursesTap: openCourses,
          onExamsTap: () {
            Navigator.of(context).pushNamed(RouteNames.examsScreen);
          },
          onResultsTap: () {
            navigationCubit?.changeIndex(3);
          },
        ),
        verticalSpace(20),
        HomeCourseSection(
          course: data?.latestCourse,
          isLoading: isLoading,
          onViewAllTap: openCourses,
          onCourseTap: openCourses,
          onStartLearningTap: openCourses,
          onRefreshPressed: () {
            context.read<HomeCubit>().refresh();
          },
        ),
      ],
    );
  }
}
