import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_cubit.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_state.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_states/lesson_details_failure_state.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_states/lesson_details_loading_state.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_states/lesson_details_success_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonDetailScreenContent extends StatelessWidget {
  const LessonDetailScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonDetailCubit, LessonDetailState>(
      builder: (context, state) {
        final cubit = context.read<LessonDetailCubit>();

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomAppBar(title: 'مشاهدة الدرس', subTitle: state.courseTitle),
              Expanded(
                child: _buildBody(cubit: cubit, state: state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required LessonDetailCubit cubit,
    required LessonDetailState state,
  }) {
    switch (state.viewMode) {
      case LessonDetailViewMode.loading:
        return const LessonDetailsLoadingState();
      case LessonDetailViewMode.failure:
        return LessonDetailsFailureState(
          message: state.errorMessage ?? 'تعذّر تحميل الدرس.',
          onRetry: cubit.retry,
        );

      case LessonDetailViewMode.available:
        if (state.lesson == null) {
          return LessonDetailsFailureState(
            message: 'تعذّر تحميل الدرس.',
            onRetry: cubit.retry,
          );
        }
        return LessonDetailsSuccessState(state: state, cubit: cubit);
    }
  }
}
