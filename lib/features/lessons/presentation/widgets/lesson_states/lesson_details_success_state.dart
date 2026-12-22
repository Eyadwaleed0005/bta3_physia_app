import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/args/lesson_quiz_args.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/presentation/args/lesson_pdf_args.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_cubit.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_state.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_detail_screen_content_widgets/lesson_navigation_bar.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_detail_screen_content_widgets/lesson_section.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_detail_screen_content_widgets/lesson_video_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LessonDetailsSuccessState extends StatelessWidget {
  const LessonDetailsSuccessState({
    super.key,
    required this.state,
    required this.cubit,
  });

  final LessonDetailState state;
  final LessonDetailCubit cubit;

  @override
  Widget build(BuildContext context) {
    final lesson = state.lesson;

    if (lesson == null) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.only(top: 20.h, bottom: 120.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LessonVideoCard(videoUrl: lesson.youtubeUrl),
            verticalSpace(20),
            Text(
              'الدرس ${toArabicNumbers(state.lessonIndex + 1)} '
              'من ${toArabicNumbers(state.lessonsCount)}',
              textAlign: TextAlign.end,
              style: AppTextStyle.font12TextSecondaryBoldTajawal(),
            ),
            verticalSpace(8),
            Text(
              lesson.title,
              textAlign: TextAlign.end,
              style: AppTextStyle.font20TextLightBoldTajawal(),
            ),
            verticalSpace(6),
            Text(
              lesson.description,
              textAlign: TextAlign.end,
              style: AppTextStyle.font13TextMutedRegularTajawal(),
            ),
            if (lesson.hasPdf) ...[
              verticalSpace(24),
              LessonSection(
                title: 'ملف الدرس',
                description: 'يُحفظ داخل التطبيق عند أول فتح',
                buttonText: 'فتح الملف',
                isPrimary: true,
                onPressed: () => _openPdf(context, lesson),
              ),
            ],

            verticalSpace(24),
            LessonSection(
              title: 'تدريب الدرس',
              description: 'تدرب على الدرس وراجع إجاباتك',
              buttonText: 'ابدأ التدريب',
              isPrimary: false,
              onPressed: () => _startTraining(context, lesson),
            ),

            verticalSpace(28),
            LessonNavigationBar(
              hasPrevious: state.hasPrevious,
              hasNext: state.hasNext,
              onPrevious: cubit.previous,
              onNext: cubit.next,
              onBackToLessons: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  void _openPdf(BuildContext context, LessonEntity lesson) {
    Navigator.of(context).pushNamed(
      RouteNames.lessonPdfViewerScreen,
      arguments: LessonPdfArgs(lesson: lesson),
    );
  }

  void _startTraining(BuildContext context, LessonEntity lesson) {
    Navigator.of(context).pushNamed(
      RouteNames.lessonQuizScreen,
      arguments: LessonQuizArgs(
        lessonId: lesson.lessonId,
        lessonTitle: lesson.title,
        courseTitle: state.courseTitle,
      ),
    );
  }
}
