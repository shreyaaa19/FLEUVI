import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// All menstrual product options supported by FLEUVI.
enum MenstrualProduct {
  sanitaryPads(
    id: 'sanitary_pads',
    label: 'Sanitary pads',
    icon: Icons.layers_outlined,
    bgColor: AppColors.blushSoft,
    accentColor: AppColors.blushRose,
    defaultIntervalHours: 4,
    minIntervalHours: 2,
    maxIntervalHours: 6,
    guidanceTitle: 'Sanitary pad care',
    guidanceBody:
        'Check your pad regularly (often every 3–5 hours depending on flow) '
        'and change sooner if it feels saturated, wet, or uncomfortable. '
        'Wash hands before and after changing, and wrap used pads safely before disposing.',
  ),
  tampons(
    id: 'tampons',
    label: 'Tampons',
    icon: Icons.health_and_safety_outlined,
    bgColor: AppColors.lavenderSoft,
    accentColor: AppColors.lavenderDeep,
    defaultIntervalHours: 4,
    minIntervalHours: 2,
    maxIntervalHours: 8,
    guidanceTitle: 'Tampon safety',
    guidanceBody:
        'Change tampons regularly (typically every 4–8 hours) and never leave '
        'one in longer than 8 hours. Use the lowest absorbency that matches your '
        'flow. Seek prompt medical care if you notice sudden high fever, rash, '
        'dizziness, or feel unusually unwell.',
  ),
  menstrualCups(
    id: 'menstrual_cups',
    label: 'Menstrual cups',
    icon: Icons.local_drink_outlined,
    bgColor: AppColors.skySoft,
    accentColor: AppColors.skyAccent,
    defaultIntervalHours: 8,
    minIntervalHours: 4,
    maxIntervalHours: 12,
    guidanceTitle: 'Menstrual cup hygiene',
    guidanceBody:
        'Empty and rinse your cup with clean water regularly (typically every '
        '8–12 hours, following the manufacturer instructions). Wash hands well '
        'before inserting or removing, and sterilize the cup between cycles.',
  ),
  periodUnderwear(
    id: 'period_underwear',
    label: 'Period underwear',
    icon: Icons.checkroom_outlined,
    bgColor: AppColors.sageSoft,
    accentColor: AppColors.sageAccent,
    defaultIntervalHours: 8,
    minIntervalHours: 4,
    maxIntervalHours: 12,
    guidanceTitle: 'Period underwear care',
    guidanceBody:
        'Switch to a fresh pair sooner if it feels damp, full, or uncomfortable '
        '(typically within 8–12 hours, depending on the brand). Rinse in cool '
        'water after use and follow the garment washing instructions.',
  ),
  reusableClothPads(
    id: 'reusable_cloth_pads',
    label: 'Reusable cloth pads',
    icon: Icons.eco_outlined,
    bgColor: AppColors.cream,
    accentColor: AppColors.peachAccent,
    defaultIntervalHours: 4,
    minIntervalHours: 2,
    maxIntervalHours: 6,
    guidanceTitle: 'Reusable cloth pad care',
    guidanceBody:
        'Change regularly (often every 4–6 hours or sooner if wet or saturated). '
        'Store used pads in a breathable pouch when away from home, then wash '
        'thoroughly and dry completely in sunlight or a clean airy spot before reuse.',
  ),
  other(
    id: 'other',
    label: 'Other',
    icon: Icons.more_horiz_rounded,
    bgColor: AppColors.peachSoft,
    accentColor: AppColors.plumText,
    defaultIntervalHours: 4,
    minIntervalHours: 2,
    maxIntervalHours: 8,
    guidanceTitle: 'General product care',
    guidanceBody:
        'Follow the product manufacturer hygiene guidelines carefully, wash '
        'hands before and after changing, and check or change sooner if a '
        'product feels saturated, wet, or uncomfortable.',
  );

  const MenstrualProduct({
    required this.id,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
    required this.defaultIntervalHours,
    required this.minIntervalHours,
    required this.maxIntervalHours,
    required this.guidanceTitle,
    required this.guidanceBody,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
  final int defaultIntervalHours;
  final int minIntervalHours;
  final int maxIntervalHours;
  final String guidanceTitle;
  final String guidanceBody;

  static MenstrualProduct? fromId(String id) {
    for (final product in MenstrualProduct.values) {
      if (product.id == id) return product;
    }
    return null;
  }
}

/// Flow selection used specifically for sanitary pad reminder pacing.
enum PadFlowPace {
  light(
    id: 'light',
    label: 'Light',
    suggestedHours: 5,
    note: 'Gentle default check every 5 hours (sooner if wet or uncomfortable).',
  ),
  medium(
    id: 'medium',
    label: 'Medium',
    suggestedHours: 4,
    note: 'Gentle default check every 4 hours (sooner if saturated or uncomfortable).',
  ),
  heavy(
    id: 'heavy',
    label: 'Heavy',
    suggestedHours: 3,
    note: 'Gentle default check every 3 hours (change sooner whenever needed).',
  );

  const PadFlowPace({
    required this.id,
    required this.label,
    required this.suggestedHours,
    required this.note,
  });

  final String id;
  final String label;
  final int suggestedHours;
  final String note;

  static PadFlowPace fromId(String? id) {
    for (final pace in PadFlowPace.values) {
      if (pace.id == id) return pace;
    }
    return PadFlowPace.medium;
  }
}
