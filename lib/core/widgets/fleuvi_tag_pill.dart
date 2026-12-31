import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Compact rounded pill used for phase labels, badges, and category tags.
class FleuviTagPill extends StatelessWidget {
  const FleuviTagPill({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppColors.blushSoft,
    this.textColor = AppColors.blushRose,
  });

  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: textColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: textColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
