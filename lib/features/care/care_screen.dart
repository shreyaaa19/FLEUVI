import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import 'care_category_screen.dart';
import 'data/care_content.dart';
import 'dos_and_donts_screen.dart';
import 'product_safety_screen.dart';
import 'widgets/care_illustrations.dart';

/// Phase 6 full Care Hub connecting evidence-based educational guides
/// and the dedicated private Personal Health Diary.
class CareScreen extends StatelessWidget {
  const CareScreen({
    super.key,
    required this.diaryEntryCount,
    required this.onOpenDiary,
  });

  final int diaryEntryCount;
  final VoidCallback onOpenDiary;

  void _openHygiene(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CareCategoryScreen(
          title: 'Period Hygiene Guide',
          subtitle: '6 practical, gentle hygiene topics',
          articles: CareContent.periodHygieneArticles,
        ),
      ),
    );
  }

  void _openFoodAndHydration(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CareCategoryScreen(
          title: 'Food & Hydration',
          subtitle: 'Balanced nourishment & comfort options',
          articles: CareContent.foodAndHydrationArticles,
          disclaimerText:
              'Foods support wellness — they do not cure menstrual symptoms.',
        ),
      ),
    );
  }

  void _openPainAndSelfCare(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CareCategoryScreen(
          title: 'Pain & Self-Care',
          subtitle: 'Comfort tips & when to see a doctor',
          articles: CareContent.painAndSelfCareArticles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Care', style: textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                'Evidence-based menstrual care guides and your private diary.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),

              // Care Hub Hero Card with soft feminine illustration
              FleuviCard(
                gradient: AppColors.heroGradient,
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FleuviTagPill(
                            label: 'Safe • Evidence-based',
                            icon: Icons.verified_user_outlined,
                            backgroundColor: AppColors.pureWhite,
                            textColor: AppColors.lavenderDeep,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Your cozy care library',
                            style: textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Clear, myth-free guidance for comfort — never medical diagnosis.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.plumText.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const CareHubIllustration(size: 86),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Dedicated Personal Health Diary entry card
              FleuviCard(
                onTap: onOpenDiary,
                color: AppColors.cream,
                borderColor: AppColors.creamDeep,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const FleuviIconBadge(
                      icon: Icons.edit_note_rounded,
                      backgroundColor: AppColors.pureWhite,
                      iconColor: AppColors.peachAccent,
                      size: 50,
                      iconSize: 26,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personal Health Diary',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            diaryEntryCount == 0
                                ? 'Write private notes & observations'
                                : '$diaryEntryCount ${diaryEntryCount == 1 ? "entry" : "entries"} saved privately',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FleuviButton(
                      label: 'Open',
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      onPressed: onOpenDiary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 5 Educational Care Hub Categories
              _CareCategoryTile(
                icon: Icons.clean_hands_outlined,
                title: 'Period Hygiene Guide',
                subtitle:
                    'Pad usage, changing frequency, handwashing, disposal, skin care, travel & sleep.',
                badgeColor: AppColors.blushSoft,
                iconColor: AppColors.blushRose,
                tag: '6 guides',
                onTap: () => _openHygiene(context),
              ),
              const SizedBox(height: 12),
              _CareCategoryTile(
                icon: Icons.health_and_safety_outlined,
                title: 'Menstrual Product Safety',
                subtitle:
                    'Separate guides for pads, tampons, cups, period underwear & reusable cloth pads.',
                badgeColor: AppColors.lavenderSoft,
                iconColor: AppColors.lavenderDeep,
                tag: '5 products',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProductSafetyScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _CareCategoryTile(
                icon: Icons.rule_rounded,
                title: "Do's, Don'ts & Myths",
                subtitle:
                    'Hygiene, exercise, bathing, sleep, food, discomfort & myth-busting facts.',
                badgeColor: AppColors.skySoft,
                iconColor: AppColors.skyAccent,
                tag: '6 myths',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DosAndDontsScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _CareCategoryTile(
                icon: Icons.local_cafe_outlined,
                title: 'Food & Hydration',
                subtitle:
                    'Iron-rich foods, fruits & veggies, balanced meals, water & soothing options.',
                badgeColor: AppColors.sageSoft,
                iconColor: AppColors.sageAccent,
                tag: '5 topics',
                onTap: () => _openFoodAndHydration(context),
              ),
              const SizedBox(height: 12),
              _CareCategoryTile(
                icon: Icons.self_improvement_rounded,
                title: 'Pain & Self-Care',
                subtitle:
                    'Warm compresses, gentle stretching, relaxation, sleep & when to see a doctor.',
                badgeColor: AppColors.peachSoft,
                iconColor: AppColors.peachAccent,
                tag: 'Safety',
                onTap: () => _openPainAndSelfCare(context),
              ),

              const SizedBox(height: 18),

              // Health safety disclaimer
              FleuviCard(
                color: AppColors.blushMist,
                showShadow: false,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.blushRose,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppConstants.wellnessDisclaimer,
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CareCategoryTile extends StatelessWidget {
  const _CareCategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeColor,
    required this.iconColor,
    required this.tag,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color badgeColor;
  final Color iconColor;
  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FleuviIconBadge(
            icon: icon,
            backgroundColor: badgeColor,
            iconColor: iconColor,
            size: 50,
            iconSize: 24,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: textTheme.titleMedium),
                    ),
                    const SizedBox(width: 6),
                    FleuviTagPill(
                      label: tag,
                      backgroundColor: badgeColor,
                      textColor: iconColor,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
