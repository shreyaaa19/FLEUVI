import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/care_guide.dart';
import 'data/care_content.dart';

/// Hub displaying 5 separate menstrual product safety & cleaning guides.
class ProductSafetyScreen extends StatelessWidget {
  const ProductSafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.pureWhite,
                      shape: const CircleBorder(
                        side: BorderSide(color: AppColors.hairline),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.plumText,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Product Safety Guides',
                            style: textTheme.headlineSmall,
                          ),
                          Text(
                            'Separate usage, cleaning & safety tips',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.plumLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FleuviTagPill(
                            label: 'Tap any product for full instructions',
                            icon: Icons.verified_user_outlined,
                            backgroundColor: AppColors.cream,
                            textColor: AppColors.plumMuted,
                          ),
                          const SizedBox(height: 16),
                          ...CareContent.productSafetyGuides.map(
                            (guide) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FleuviCard(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        ProductSafetyDetailScreen(guide: guide),
                                  ),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    FleuviIconBadge(
                                      icon: guide.icon,
                                      backgroundColor: guide.bgColor,
                                      iconColor: guide.accentColor,
                                      size: 50,
                                      iconSize: 24,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            guide.name,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            guide.tagline,
                                            style: textTheme.bodySmall,
                                          ),
                                          const SizedBox(height: 6),
                                          FleuviTagPill(
                                            label: guide.changeWindow,
                                            backgroundColor: guide.bgColor,
                                            textColor: guide.accentColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.plumLight,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dedicated detail guide for one specific menstrual product.
class ProductSafetyDetailScreen extends StatelessWidget {
  const ProductSafetyDetailScreen({super.key, required this.guide});

  final ProductSafetyGuide guide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.pureWhite,
                      shape: const CircleBorder(
                        side: BorderSide(color: AppColors.hairline),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.plumText,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(guide.name, style: textTheme.headlineSmall),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FleuviCard(
                            gradient: AppColors.heroGradient,
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                FleuviIconBadge(
                                  icon: guide.icon,
                                  backgroundColor: AppColors.pureWhite,
                                  iconColor: guide.accentColor,
                                  size: 54,
                                  iconSize: 26,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        guide.tagline,
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        guide.changeWindow,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: guide.accentColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionCard(
                            title: 'How to use safely',
                            icon: Icons.check_circle_outline_rounded,
                            bgColor: AppColors.sageSoft,
                            accent: AppColors.sageAccent,
                            bullets: guide.usageSteps,
                          ),
                          const SizedBox(height: 12),
                          _SectionCard(
                            title: 'Cleaning & disposal',
                            icon: Icons.clean_hands_outlined,
                            bgColor: AppColors.skySoft,
                            accent: AppColors.skyAccent,
                            bullets: guide.cleaningAndDisposal,
                          ),
                          const SizedBox(height: 12),
                          _SectionCard(
                            title: 'Important safety notes',
                            icon: Icons.health_and_safety_outlined,
                            bgColor: AppColors.blushSoft,
                            accent: AppColors.blushRose,
                            bullets: guide.safetyNotes,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.bgColor,
    required this.accent,
    required this.bullets,
  });

  final String title;
  final IconData icon;
  final Color bgColor;
  final Color accent;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FleuviIconBadge(
                icon: icon,
                backgroundColor: bgColor,
                iconColor: accent,
                size: 38,
                iconSize: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.plumText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
