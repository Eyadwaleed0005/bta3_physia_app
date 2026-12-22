import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_details_state.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/course_details_screen_content_widgets/course_details_header.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/courses_states/courses_empty_state.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/courses_states/courses_failure_states.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/courses_states/courses_loading_state.dart';
import 'package:bta3_physia/features/lessons/presentation/args/lesson_detail_args.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDetailsScreenContent extends StatelessWidget {
  const CourseDetailsScreenContent({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomAppBar(
                title: 'تفاصيل الكورس',
                subTitle: state.course?.name ?? '',
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(top: 16.h),
                  child: _buildBody(context, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, CourseDetailsState state) {
    final cubit = context.read<CourseDetailsCubit>();

    switch (state.courseStatus) {
      case CourseDetailsStatus.loading:
        return const CoursesLoadingState(itemCount: 2);

      case CourseDetailsStatus.failure:
      case CourseDetailsStatus.empty:
        return CoursesFailureState(
          title: 'تعذّر تحميل الكورس',
          message: state.courseErrorMessage ?? 'تعذّر تحميل الكورس.',
          onRetryPressed: cubit.retry,
        );

      case CourseDetailsStatus.success:
        final course = state.course;

        if (course == null) {
          return CoursesFailureState(
            title: 'تعذّر تحميل الكورس',
            message: 'تعذّر تحميل الكورس.',
            onRetryPressed: cubit.retry,
          );
        }

        return _buildCourseContent(context, state, cubit, course);
    }
  }

  Widget _buildCourseContent(
    BuildContext context,
    CourseDetailsState state,
    CourseDetailsCubit cubit,
    CourseEntity course,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CourseDetailsHeader(course: course),
        verticalSpace(26),
        Row(
          children: [
            if (state.lessonsStatus == CourseDetailsStatus.success)
              Text(
                '${toArabicNumbers(state.lessonCount)} دروس',
                style: AppTextStyle.font13TextSecondaryBoldTajawal(),
              ),
            const Spacer(),
            Text('الدروس', style: AppTextStyle.font18TextLightBoldTajawal()),
          ],
        ),
        verticalSpace(12),
        _buildLessons(context, state, cubit),
        verticalSpace(24),
      ],
    );
  }

  Widget _buildLessons(
    BuildContext context,
    CourseDetailsState state,
    CourseDetailsCubit cubit,
  ) {
    switch (state.lessonsStatus) {
      case CourseDetailsStatus.loading:
        return const CoursesLoadingState(itemCount: 2);

      case CourseDetailsStatus.failure:
        return CoursesFailureState(
          title: 'تعذّر تحميل الدروس',
          message: state.lessonsErrorMessage ?? 'تعذّر تحميل الدروس.',
          onRetryPressed: cubit.retryLessons,
        );

      case CourseDetailsStatus.empty:
        return CoursesEmptyState(
          title: 'لا توجد دروس',
          message: 'لم تُضف دروس لهذا الكورس بعد.',
          image: AppImage().blueBook,
          onRefreshPressed: cubit.retryLessons,
        );

      case CourseDetailsStatus.success:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) => LessonCard(
                lesson: state.lessons[index],
                onTap: () => _openLesson(context, state, index),
              ),
              separatorBuilder: (context, index) => verticalSpace(10),
              itemCount: state.lessons.length,
            ),
          ],
        );
    }
  }

  void _openLesson(
    BuildContext context,
    CourseDetailsState state,
    int lessonIndex,
  ) {
    final course = state.course;

    if (course == null) {
      return;
    }

    final lessonIds = state.lessons
        .map((lesson) => lesson.lessonId)
        .toList(growable: false);

    Navigator.of(context).pushNamed(
      RouteNames.lessonDetailScreen,
      arguments: LessonDetailArgs(
        lessonIds: lessonIds,
        lessonIndex: lessonIndex,
        courseTitle: course.name,
      ),
    );
  }
}
