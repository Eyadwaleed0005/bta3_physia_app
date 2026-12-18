import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class HomeLoadingState extends StatelessWidget {
  const HomeLoadingState.courseCard({super.key})
    : _child = const _HomeCourseCardSkeleton(),
      _showLiveCardFrame = false;

  const HomeLoadingState.liveCard({super.key})
    : _child = const _HomeLiveCardSkeleton(),
      _showLiveCardFrame = true;

  final Widget _child;
  final bool _showLiveCardFrame;

  @override
  Widget build(BuildContext context) {
    final shimmer = Shimmer.fromColors(
      baseColor: ColorPalette.fieldBorder,
      highlightColor: ColorPalette.teal400,
      child: _child,
    );

    if (!_showLiveCardFrame) return shimmer;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorPalette.fieldFill,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ColorPalette.fieldBorder),
      ),
      child: shimmer,
    );
  }
}

class HomeSkeletonBox extends StatelessWidget {
  const HomeSkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 8,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: ColorPalette.fieldBorder,
        borderRadius: BorderRadius.circular(radius.r),
      ),
    );
  }
}

class _HomeLiveCardSkeleton extends StatelessWidget {
  const _HomeLiveCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(14.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              HomeSkeletonBox(width: 20.r, height: 20.r),
              HomeSkeletonBox(width: 92.w, height: 14.h),
            ],
          ),
          verticalSpace(14),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: HomeSkeletonBox(height: 44.h, radius: 12),
              ),
              horizontalSpace(10),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    HomeSkeletonBox(width: 138.w, height: 17.h),
                    verticalSpace(8),
                    HomeSkeletonBox(width: 96.w, height: 12.h),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeCourseCardSkeleton extends StatelessWidget {
  const _HomeCourseCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSkeletonBox(height: 160.h, radius: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              HomeSkeletonBox(width: 132.w, height: 19.h),
              verticalSpace(8),
              HomeSkeletonBox(width: 184.w, height: 13.h),
              verticalSpace(12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HomeSkeletonBox(width: 70.w, height: 16.h),
                  HomeSkeletonBox(width: 54.w, height: 24.h, radius: 20),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
