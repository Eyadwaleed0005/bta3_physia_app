import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, this.onTap});

  final LessonEntity lesson;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: ColorPalette.fieldFill,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ColorPalette.fieldBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    lesson.title,
                    textAlign: TextAlign.end,
                    style: AppTextStyle.font15TextLightBoldTajawal(),
                  ),
                  if (lesson.description.trim().isNotEmpty) ...[
                    verticalSpace(4),
                    Text(
                      lesson.description,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.font12TextMutedRegularTajawal(),
                    ),
                  ],
                  verticalSpace(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (lesson.hasPdf)
                        Text(
                          'ملف PDF',
                          style:
                              AppTextStyle.font11TextSecondaryRegularTajawal(),
                        ),
                      if (lesson.hasPdf && lesson.hasVideo) ...[
                        horizontalSpace(6),
                        Text(
                          '·',
                          style:
                              AppTextStyle.font11TextSecondaryRegularTajawal(),
                        ),
                        horizontalSpace(6),
                      ],
                      if (lesson.hasVideo)
                        Text(
                          'فيديو',
                          style:
                              AppTextStyle.font11TextSecondaryRegularTajawal(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            horizontalSpace(12),
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  gradient: ColorPalette.primaryGradient,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: ColorPalette.fieldBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildThumbnail(lesson.youtubeUrl),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(String youtubeUrl) {
    final thumbnailUrl = _youtubeThumbnailUrl(youtubeUrl);
    final fallbackAsset = AppImage().courseBanner;

    if (thumbnailUrl == null) {
      return Image.asset(
        fallbackAsset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      );
    }

    return CachedNetworkImage(
      imageUrl: thumbnailUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) => Image.asset(
        fallbackAsset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
      errorWidget: (_, _, _) => Image.asset(
        fallbackAsset,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
    );
  }

  String? _youtubeThumbnailUrl(String value) {
    final normalizedUrl = value.trim();

    if (normalizedUrl.isEmpty) {
      return null;
    }

    final videoId = YoutubePlayerController.convertUrlToId(normalizedUrl);

    if (videoId == null || videoId.trim().isEmpty) {
      return null;
    }

    return 'https://img.youtube.com/vi/${videoId.trim()}/hqdefault.jpg';
  }
}
