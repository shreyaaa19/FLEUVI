import 'package:flutter/material.dart';

/// General educational article shown inside Period Hygiene, Food & Hydration,
/// and Pain & Self-Care sections.
class CareArticle {
  const CareArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
    required this.bullets,
    this.safetyTip,
    this.isWarning = false,
  });

  final String id;
  final String title;
  final String summary;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
  final List<String> bullets;
  final String? safetyTip;
  final bool isWarning;
}

/// Separate product-specific guide covering usage, cleaning, and safety.
class ProductSafetyGuide {
  const ProductSafetyGuide({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
    required this.changeWindow,
    required this.usageSteps,
    required this.cleaningAndDisposal,
    required this.safetyNotes,
  });

  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
  final String changeWindow;
  final List<String> usageSteps;
  final List<String> cleaningAndDisposal;
  final List<String> safetyNotes;
}

/// Evidence-based Do's and Don'ts pair grouped by everyday topic.
class DoDontTopic {
  const DoDontTopic({
    required this.id,
    required this.title,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
    required this.dos,
    required this.donts,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
  final List<String> dos;
  final List<String> donts;
}

/// Evidence-based menstrual myth vs fact entry.
class MythFactItem {
  const MythFactItem({
    required this.myth,
    required this.fact,
  });

  final String myth;
  final String fact;
}
