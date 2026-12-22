import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/transition/app_transition.dart';
import 'package:bta3_physia/features/lessons/presentation/args/lesson_detail_args.dart';
import 'package:bta3_physia/features/lessons/presentation/args/lesson_pdf_args.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_cubit.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_pdf_cubit.dart';
import 'package:bta3_physia/features/lessons/presentation/screens/lesson_detail_screen.dart';
import 'package:bta3_physia/features/lessons/presentation/screens/lesson_pdf_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class LessonsRoutes {
  const LessonsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.lessonDetailScreen:
        final Object? arguments = settings.arguments;

        if (arguments is! LessonDetailArgs) {
          return null;
        }

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<LessonDetailCubit>(
            create: (_) => getIt<LessonDetailCubit>()
              ..load(
                lessonIds: arguments.lessonIds,
                lessonIndex: arguments.lessonIndex,
                courseTitle: arguments.courseTitle,
              ),
            child: const LessonDetailScreen(),
          ),
        );

      case RouteNames.lessonPdfViewerScreen:
        final Object? arguments = settings.arguments;

        if (arguments is! LessonPdfArgs) {
          return null;
        }

        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider<LessonPdfCubit>(
            create: (_) =>
                getIt<LessonPdfCubit>()..loadPdf(lesson: arguments.lesson),
            child: LessonPdfViewerScreen(lesson: arguments.lesson),
          ),
        );

      default:
        return null;
    }
  }
}
