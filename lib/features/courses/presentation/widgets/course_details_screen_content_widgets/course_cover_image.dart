import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:flutter/material.dart';

class CourseCoverImage extends StatelessWidget {
  const CourseCoverImage({
    super.key,
    required this.coverUrl,
    this.fit = BoxFit.fill,
  });

  final String? coverUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = AppImage().courseBanner;
    final uri = Uri.tryParse(coverUrl?.trim() ?? '');

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return Image.asset(fallbackAsset, fit: fit);
    }

    return FadeInImage(
      placeholder: AssetImage(fallbackAsset),
      image: NetworkImage(uri.toString()),
      fit: fit,
      placeholderFit: fit,
      filterQuality: FilterQuality.high,
      imageErrorBuilder: (_, _, _) {
        return Image.asset(fallbackAsset, fit: fit);
      },
    );
  }
}
