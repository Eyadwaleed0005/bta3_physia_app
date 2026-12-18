import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/app_empty_state.dart';
import 'package:bta3_physia/features/home/domain/entities/home_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../home_states/home_loading_state.dart';

class HomeCourseSection extends StatelessWidget {
  const HomeCourseSection({
    super.key,
    required this.course,
    this.isLoading = false,
    this.sectionTitle = 'كورساتك',
    this.viewAllTitle = 'عرض الكل',
    this.actionText = 'ابدأ التعلّم',
    this.onViewAllTap,
    this.onCourseTap,
    this.onStartLearningTap,
    this.onRefreshPressed,
  });

  final HomeCoursePreviewEntity? course;
  final bool isLoading;
  final String sectionTitle;
  final String viewAllTitle;
  final String actionText;
  final VoidCallback? onViewAllTap;
  final VoidCallback? onCourseTap;
  final VoidCallback? onStartLearningTap;
  final VoidCallback? onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final latestCourse = course;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onViewAllTap,
              child: Text(
                viewAllTitle,
                style: AppTextStyle.font14TextSecondaryBoldTajawal(),
              ),
            ),
            Text(
              sectionTitle,
              style: AppTextStyle.font18TextLightBoldTajawal(),
            ),
          ],
        ),
        verticalSpace(14),
        if (isLoading)
          const HomeLoadingState.courseCard()
        else if (latestCourse == null)
          AppEmptyState(
            title: 'لا توجد كورسات حاليًا',
            subtitle: 'ستظهر الكورسات هنا عند إتاحتها.',
            icon: Icons.menu_book_rounded,
            iconColor: ColorPalette.accent,
            iconBackgroundColor: ColorPalette.fieldFill,
            titleStyle: AppTextStyle.font18TextLightBoldTajawal(),
            subtitleStyle: AppTextStyle.font14TextMutedRegularTajawal(),
            actionText: 'تحديث الصفحة',
            onAction: onRefreshPressed,
          )
        else
          _buildCourseCard(latestCourse),
      ],
    );
  }

  Widget _buildCourseCard(HomeCoursePreviewEntity course) {
    return InkWell(
      onTap: onCourseTap ?? onStartLearningTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          color: ColorPalette.fieldFill,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ColorPalette.fieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 160.h,
              width: double.infinity,
              child: _buildCover(course.coverPath),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    course.title,
                    style: AppTextStyle.font18TextLightBoldTajawal(),
                    textAlign: TextAlign.right,
                  ),
                  verticalSpace(4),
                  Text(
                    course.description,
                    style: AppTextStyle.font13TextMutedRegularTajawal(),
                    textAlign: TextAlign.right,
                  ),
                  verticalSpace(12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onStartLearningTap ?? onCourseTap,
                        child: Container(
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
                              actionText,
                              style:
                                  AppTextStyle.font14TextHighlightBoldTajawal(),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: ColorPalette.secondary,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          course.isFree ? 'مجاني' : 'مدفوع',
                          style: AppTextStyle.font13TextHighLightBoldTajawal(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCover(String? coverUrl) {
    final fallbackAsset = AppImage().courseBanner;
    final url = Uri.tryParse(coverUrl?.trim() ?? '');

    if (url == null ||
        (url.scheme != 'https' && url.scheme != 'http') ||
        url.host.isEmpty) {
      return Image.asset(fallbackAsset, fit: BoxFit.fill);
    }

    return FadeInImage(
      placeholder: AssetImage(fallbackAsset),
      image: NetworkImage(url.toString()),
      fit: BoxFit.fill,
      placeholderFit: BoxFit.fill,
      filterQuality: FilterQuality.high,
      imageErrorBuilder: (_, _, _) {
        return Image.asset(fallbackAsset, fit: BoxFit.fill);
      },
    );
  }
}
