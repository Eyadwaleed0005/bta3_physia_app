import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/course_details_screen_content_widgets/course_cover_image.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDetailsHeader extends StatelessWidget {
  const CourseDetailsHeader({super.key, required this.course});

  final CourseEntity course;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorPalette.panelGlass,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  course.name,
                  textAlign: TextAlign.end,
                  style: AppTextStyle.font18TextLightBoldTajawal(),
                ),
                if (course.description.trim().isNotEmpty) ...[
                  verticalSpace(4),
                  Text(
                    course.description,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.font12TextMutedRegularTajawal(),
                  ),
                ],
                if (course.isFree) ...[
                  verticalSpace(8),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorPalette.panelGlass,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      'مجاني',
                      style: AppTextStyle.font13TextHighLightBoldTajawal(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          horizontalSpace(8),
          Expanded(
            child: Container(
              width: 120.w,
              height: 70.w,
              decoration: BoxDecoration(
                gradient: ColorPalette.primaryGradient,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: ColorPalette.fieldBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: CourseCoverImage(coverUrl: course.imageUrl),
            ),
          ),
        ],
      ),
    );
  }
}
