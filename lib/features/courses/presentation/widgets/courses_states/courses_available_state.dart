import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/launcher/launcher.dart';
import 'package:bta3_physia/core/widgets/app_toast.dart';
import 'package:bta3_physia/core/widgets/custom_operation_result_dialog.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/courses_screen_content_widgets/course_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoursesAvailableState extends StatelessWidget {
  final List<CourseEntity> courses;

  const CoursesAvailableState({super.key, required this.courses});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      separatorBuilder: (_, _) => verticalSpace(14),
      itemBuilder: (context, i) => CourseCard(
        course: courses[i],
        onOpen: () {
          Navigator.of(context).pushNamed(
            RouteNames.courseDetailsScreen,
            arguments: courses[i].courseId,
          );
        },
        onActivate: () => _activateCourse(context, courses[i]),
      ),
    );
  }

  Future<void> _activateCourse(
    BuildContext context,
    CourseEntity course,
  ) async {
    final state = context.read<CourseCubit>().state;
    showAppToast(context, message: 'برجاء الأنتظار جاري تحميل طلبك');

    final opened = await getIt<Launcher>().callExternalPlatform(
      studentName: state.studentName,
      studentEmail: state.studentEmail,
      gradeName: state.gradeName,
      courseName: course.name,
    );

    if (opened || !context.mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return CustomOperationResultDialog(
          type: CustomOperationResultType.failure,
          title: 'تعذّر فتح واتساب',
          message:
              'حاول مرة أخرى، أو تواصل مع المدرّس على الرقم +201063881930.',
          actionText: 'حسناً',
          onActionPressed: () => Navigator.of(dialogContext).pop(),
        );
      },
    );
  }
}
