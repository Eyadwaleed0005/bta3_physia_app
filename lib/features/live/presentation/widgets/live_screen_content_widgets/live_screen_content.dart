import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/live/presentation/cubit/live_cubit.dart';
import 'package:bta3_physia/features/live/presentation/cubit/live_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_grade_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'live_body_for_mode.dart';

class LiveScreenContent extends StatelessWidget {
  const LiveScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LiveCubit>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomAppBar(
            title: 'البث المباشر',
            subTitle: 'مع مستر جمال',
            icon: Icons.refresh,
            iconTap: cubit.refresh,
            showContentOnly: false,
          ),
          verticalSpace(12),
          BlocSelector<LiveCubit, LiveState, String?>(
            selector: (state) => state.gradeName,
            builder: (context, gradeName) {
              return LiveGradeBar(grade: gradeName ?? '');
            },
          ),
          verticalSpace(16),
          Expanded(
            child: Center(
              child: BlocBuilder<LiveCubit, LiveState>(
                builder: (context, state) => LiveBodyForMode(state: state),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
