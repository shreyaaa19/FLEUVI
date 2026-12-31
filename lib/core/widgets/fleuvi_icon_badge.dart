import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pastel rounded square container that gives icons a soft, cozy look.
class FleuviIconBadge extends StatelessWidget {
  const FleuviIconBadge({
    super.key,
    required this.icon,
    this.backgroundColor = AppColors.blushSoft,
    this.iconColor = AppColors.blushRose,
    this.size = 44,
    this.iconSize = 22,
    this.borderRadius,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double iconSize;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius ?? size * 0.34),
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }
}
