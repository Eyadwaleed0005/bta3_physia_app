import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show TickerCanceled;
import 'package:flutter_screenutil/flutter_screenutil.dart';

OverlayEntry? _activeToastEntry;

void showAppToast(
  BuildContext context, {
  required String message,
  IconData? icon = Icons.check_circle_rounded,
  Duration duration = const Duration(milliseconds: 1500),
  AlignmentGeometry alignment = Alignment.center,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);

  _activeToastEntry?.remove();

  late final OverlayEntry overlayEntry;
  overlayEntry = OverlayEntry(
    builder: (_) => _AppToastOverlay(
      message: message,
      icon: icon,
      duration: duration,
      alignment: alignment,
      padding: padding,
      onDismiss: () {
        if (!identical(_activeToastEntry, overlayEntry)) return;

        _activeToastEntry = null;
        overlayEntry.remove();
      },
    ),
  );

  _activeToastEntry = overlayEntry;
  overlay.insert(overlayEntry);
}

class _AppToastOverlay extends StatefulWidget {
  const _AppToastOverlay({
    required this.message,
    required this.icon,
    required this.duration,
    required this.alignment,
    required this.padding,
    required this.onDismiss,
  });

  final String message;
  final IconData? icon;
  final Duration duration;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;
  final VoidCallback onDismiss;

  @override
  State<_AppToastOverlay> createState() => _AppToastOverlayState();
}

class _AppToastOverlayState extends State<_AppToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      ),
    );

    _showToast();
  }

  Future<void> _showToast() async {
    try {
      await _controller.forward().orCancel;
      await Future<void>.delayed(widget.duration);

      if (!mounted) return;

      await _controller.reverse().orCancel;
      if (mounted) widget.onDismiss();
    } on TickerCanceled {
      return;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.icon;

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Padding(
            padding: widget.padding,
            child: Align(
              alignment: widget.alignment,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 280.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorPalette.textPrimary.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 20.r,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: ColorPalette.accent, size: 24.sp),
                            horizontalSpace(10),
                          ],
                          Flexible(
                            child: Text(
                              widget.message,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTextStyle.font15SurfaceMediumTajawal(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
