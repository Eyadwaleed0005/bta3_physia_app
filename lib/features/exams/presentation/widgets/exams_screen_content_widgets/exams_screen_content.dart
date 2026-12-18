import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/exams_screen_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exams_screen_content_widgets/exams_body_for_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamsScreenContent extends StatelessWidget {
  const ExamsScreenContent({super.key, this.subTitle = 'امتحانات صفّك'});

  final String subTitle;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExamsScreenCubit, ExamsScreenState>(
      listenWhen: (_, current) => current is ExamsScreenSessionReady,
      listener: (context, state) async {
        if (state is! ExamsScreenSessionReady) return;

        final cubit = context.read<ExamsScreenCubit>();

        await Navigator.of(
          context,
        ).pushNamed<void>(RouteNames.examSolveScreen, arguments: state.session);

        if (context.mounted && !cubit.isClosed) {
          cubit.restoreExamsState();
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomAppBar(title: 'الامتحانات', subTitle: subTitle),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ExamsBodyForMode(state: state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
