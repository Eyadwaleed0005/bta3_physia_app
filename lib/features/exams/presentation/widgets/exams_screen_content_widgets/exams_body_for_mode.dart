import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_list_item_entity.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/exams_screen_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exams_states/exams_available_state.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exams_states/exams_empty_state.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exams_states/exams_failure_state.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exams_states/exams_loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsBodyForMode extends StatelessWidget {
  const ExamsBodyForMode({super.key, required this.state});

  final ExamsScreenState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExamsScreenCubit>();

    final body = switch (state) {
      ExamsScreenInitial() || ExamsScreenLoading() => const ExamsLoadingState(),
      ExamsScreenEmpty() => ExamsEmptyState(
        onRefreshPressed: cubit.retryLoading,
      ),
      ExamsScreenFailure() => ExamsFailureState(
        onRetryPressed: cubit.retryLoading,
      ),
      ExamsScreenSuccess(:final exams) => _buildAvailable(cubit, exams),
      ExamsScreenOpeningExam(:final exams, :final examId) => _buildAvailable(
        cubit,
        exams,
        openingExamId: examId,
      ),
      ExamsScreenSessionReady(:final exams) => _buildAvailable(cubit, exams),
      ExamsScreenActionFailure(:final exams, :final error) => _buildAvailable(
        cubit,
        exams,
        errorMessage: error.message,
      ),
    };

    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: body,
    );
  }

  Widget _buildAvailable(
    ExamsScreenCubit cubit,
    List<StudentExamListItemEntity> exams, {
    String? openingExamId,
    String? errorMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'متاحة لصفّك، دون اشتراك في كورس.',
          style: AppTextStyle.font13TextMutedRegularTajawal(),
        ),
        if (errorMessage != null) ...[
          verticalSpace(8),
          Text(
            errorMessage,
            textAlign: TextAlign.right,
            style: AppTextStyle.font13TextMutedRegularTajawal(),
          ),
        ],
        verticalSpace(12),
        ExamsAvailableState(
          exams: exams,
          openingExamId: openingExamId,
          onOpenExam: (item) => cubit.openExam(examItem: item),
        ),
      ],
    );
  }
}
