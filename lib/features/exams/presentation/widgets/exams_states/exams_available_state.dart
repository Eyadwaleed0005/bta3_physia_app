import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_list_item_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../exams_screen_content_widgets/exam_card.dart';

class ExamsAvailableState extends StatelessWidget {
  const ExamsAvailableState({
    super.key,
    required this.exams,
    required this.onOpenExam,
    this.openingExamId,
  });

  final List<StudentExamListItemEntity> exams;
  final ValueChanged<StudentExamListItemEntity> onOpenExam;
  final String? openingExamId;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 120.h),
      itemCount: exams.length,
      separatorBuilder: (_, _) => verticalSpace(16),
      itemBuilder: (context, index) {
        final item = exams[index];

        return ExamCard(
          key: ValueKey(item.exam.examId),
          item: item,
          isOpening: openingExamId == item.exam.examId,
          onStart: openingExamId == null ? () => onOpenExam(item) : null,
        );
      },
    );
  }
}
