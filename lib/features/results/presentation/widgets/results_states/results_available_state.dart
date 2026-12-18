import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/features/results/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/results/presentation/widgets/results_screen_content_widgets/result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResultsAvailableState extends StatelessWidget {
  const ResultsAvailableState({
    super.key,
    required this.results,
    required this.onResultTap,
  });

  final List<StudentExamResultEntity> results;
  final ValueChanged<StudentExamResultEntity> onResultTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 120.h),
      itemCount: results.length,
      separatorBuilder: (_, _) => verticalSpace(16),
      itemBuilder: (context, index) {
        final result = results[index];
        return ResultCard(result: result, onTap: () => onResultTap(result));
      },
    );
  }
}
