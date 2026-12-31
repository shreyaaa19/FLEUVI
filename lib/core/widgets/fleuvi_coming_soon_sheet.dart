import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'fleuvi_button.dart';
import 'fleuvi_icon_badge.dart';
import 'fleuvi_tag_pill.dart';

/// Friendly bottom sheet shown when tapping a feature planned for a later phase.
/// Keeps every Phase 1 button responsive without adding fake data.
Future<void> showFleuviComingSoonSheet(
  BuildContext context, {
  required String title,
  required String description,
  required String phaseLabel,
  IconData icon = Icons.auto_awesome_rounded,
  Color badgeColor = AppColors.lavenderSoft,
  Color iconColor = AppColors.lavenderDeep,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.softWhite,
    builder: (sheetContext) {
      final textTheme = Theme.of(sheetContext).textTheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FleuviIconBadge(
                icon: icon,
                backgroundColor: badgeColor,
                iconColor: iconColor,
                size: 62,
                iconSize: 30,
              ),
              const SizedBox(height: 16),
              FleuviTagPill(
                label: phaseLabel,
                backgroundColor: AppColors.lavenderSoft,
                textColor: AppColors.lavenderDeep,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 22),
              FleuviButton(
                label: 'Got it',
                expand: true,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
