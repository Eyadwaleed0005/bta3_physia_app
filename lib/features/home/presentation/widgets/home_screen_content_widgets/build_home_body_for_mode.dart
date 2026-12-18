import 'package:bta3_physia/core/widgets/app_error_state.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'build_full_content.dart';

class BuildHomeBodyForMode extends StatelessWidget {
  const BuildHomeBodyForMode({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      HomeLoading() => const BuildFullContent(data: null),
      HomeFailure(:final error) => Padding(
        padding: EdgeInsets.only(top: 40.h),
        child: AppErrorState(
          message: error.message,
          onRetry: () {
            context.read<HomeCubit>().refresh();
          },
        ),
      ),
      HomeLoaded(:final data) => BuildFullContent(data: data),
    };
  }
}
