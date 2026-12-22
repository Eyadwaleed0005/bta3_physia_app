import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/courses/presentation/widgets/course_details_screen_content_widgets/course_cover_image.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    this.onOpen,
    this.onActivate,
  });

  final CourseEntity course;
  final VoidCallback? onOpen;
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) {
    final canOpen = course.canOpen;

    return InkWell(
      onTap: canOpen ? onOpen : onActivate,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorPalette.fieldFill,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: ColorPalette.fieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: 160.h,
              width: double.infinity,
              child: CourseCoverImage(coverUrl: course.imageUrl),
            ),
            verticalSpace(6),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    course.name,
                    style: AppTextStyle.font18TextLightBoldTajawal(),
                  ),
                  verticalSpace(6),
                  Text(
                    course.description,
                    style: AppTextStyle.font13TextMutedRegularTajawal(),
                  ),
                  verticalSpace(16),
                  if (canOpen)
                    Row(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: ColorPalette.textHighLight,
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 3.h),
                            child: Text(
                              'ابدأ التعلّم',
                              style:
                                  AppTextStyle.font14TextHighlightBoldTajawal(),
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (course.isFree)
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
                              style:
                                  AppTextStyle.font13TextHighLightBoldTajawal(),
                            ),
                          )
                        else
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
                              'مفعّل',
                              style:
                                  AppTextStyle.font13TextHighLightBoldTajawal(),
                            ),
                          ),
                      ],
                    )
                  else
                    CustomButton(
                      onPressed: onActivate,
                      height: 48.h,
                      background: ColorPalette.accent,
                      foreground: ColorPalette.textPrimary,
                      borderRadius: 24.r,
                      text: 'تفعيل الاشتراك',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      textStyle: AppTextStyle.font15TextPrimaryBoldTajawal(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
