import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/start_exam_screen_cubit.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart'
    as results;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exam_solve_body_for_mode.dart';

class ExamSolveScreenContent extends StatelessWidget {
  const ExamSolveScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StartExamScreenCubit, StartExamScreenState>(
      listenWhen: (previous, current) =>
          current is StartExamScreenResultReady &&
          previous is! StartExamScreenResultReady,
      listener: (context, state) {
        if (state is! StartExamScreenResultReady) return;

        final result = state.result;

        Navigator.of(context).pushReplacementNamed<void, void>(
          RouteNames.examResultScreen,
          arguments: results.StudentExamResultEntity(
            resultId: result.resultId,
            examId: result.examId,
            examName: result.examName,
            studentObtainedScore: result.score.toDouble(),
            examTotalScore: result.totalScore.toDouble(),
            examSubmittedAt: result.submittedAt,
          ),
        );
      },
      builder: (context, state) {
        final subTitle = state is StartExamScreenDataState
            ? state.session.exam.examName
            : 'الامتحانات';

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(title: 'حل الامتحان', subTitle: subTitle),
              verticalSpace(16),
              Expanded(child: ExamSolveBodyForMode(state: state)),
            ],
          ),
        );
      },
    );
  }
}
