import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/transition/app_transition.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/results/presentation/cubit/results_cubit.dart';
import 'package:bta3_physia/features/results/presentation/screens/exam_result_screen.dart';
import 'package:bta3_physia/features/results/presentation/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class ResultsRoutes {
  const ResultsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.resultScreen:
        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ResultsCubit>(
            create: (_) => getIt<ResultsCubit>()..refresh(),
            child: const ResultsScreen(),
          ),
        );

      case RouteNames.examResultScreen:
        final arguments = settings.arguments;

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ResultsCubit>(
            create: (_) {
              final cubit = getIt<ResultsCubit>();

              if (arguments is StudentExamResultEntity) {
                cubit.load(arguments);
              } else {
                cubit.markFailure();
              }

              return cubit;
            },
            child: const ExamResultScreen(),
          ),
        );

      default:
        return null;
    }
  }
}
