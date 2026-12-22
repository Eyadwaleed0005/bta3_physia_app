import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/transition/app_transition.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/screens/course_details_screen.dart';
import 'package:bta3_physia/features/courses/presentation/screens/courses_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class CoursesRoutes {
  const CoursesRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.coursesScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseCubit>(
            create: (_) => getIt<CourseCubit>()..load(),
            child: const CoursesScreen(),
          ),
        );

      case RouteNames.courseDetailsScreen:
        final Object? arguments = settings.arguments;
        final String courseId = arguments is String ? arguments : '';

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<CourseDetailsCubit>(
            create: (_) =>
                getIt<CourseDetailsCubit>()..load(courseId: courseId),
            child: CourseDetailsScreen(courseId: courseId),
          ),
        );

      default:
        return null;
    }
  }
}
