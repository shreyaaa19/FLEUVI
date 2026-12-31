import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft, rounded card container used across every FLEUVI screen.
class FleuviCard extends StatelessWidget {
  const FleuviCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.pureWhite,
    this.gradient,
    this.borderRadius = 24,
    this.borderColor,
    this.onTap,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Gradient? gradient;
  final double borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      borderRadius: radius,
      border: Border.all(
        color: borderColor ??
            (gradient != null
                ? AppColors.pureWhite.withValues(alpha: 0.9)
                : AppColors.hairline),
        width: 1,
      ),
      boxShadow: showShadow
          ? const [
              BoxShadow(
                color: AppColors.shadowTint,
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ]
          : null,
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: Material(
          type: MaterialType.transparency,
          child: child,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: decoration,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
