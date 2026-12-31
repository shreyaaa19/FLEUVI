import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum FleuviButtonVariant { primary, secondary, soft }

/// Reusable pill-shaped button for FLEUVI with gentle tactile feedback.
class FleuviButton extends StatelessWidget {
  const FleuviButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FleuviButtonVariant.primary,
    this.expand = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FleuviButtonVariant variant;
  final bool expand;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isPrimary = variant == FleuviButtonVariant.primary;
    final bool isSecondary = variant == FleuviButtonVariant.secondary;

    final Color foregroundColor = isPrimary
        ? AppColors.pureWhite
        : (isSecondary ? AppColors.blushRose : AppColors.plumText);

    final BoxDecoration decoration = BoxDecoration(
      gradient: isPrimary ? AppColors.primaryButtonGradient : null,
      color: isPrimary
          ? null
          : (isSecondary ? AppColors.pureWhite : AppColors.blushSoft),
      borderRadius: BorderRadius.circular(999),
      border: isSecondary
          ? Border.all(color: AppColors.blushPink.withValues(alpha: 0.75))
          : null,
      boxShadow: isPrimary
          ? [
              BoxShadow(
                color: AppColors.blushRose.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(color: foregroundColor),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: onPressed == null ? 0.55 : 1,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            decoration: decoration,
            child: Padding(
              padding: padding,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
