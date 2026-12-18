import 'package:bta3_physia/core/style/app_color.dart';
import 'package:flutter/material.dart';

class CustomRefreshIndicator extends StatelessWidget {
  const CustomRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: ColorPalette.accent,
      backgroundColor: ColorPalette.fieldFill,
      semanticsLabel: 'تحديث الصفحة',
      child: child,
    );
  }
}
