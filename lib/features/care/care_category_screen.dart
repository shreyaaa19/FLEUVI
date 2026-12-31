import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/care_guide.dart';

/// Clean, beginner-friendly reader screen for Period Hygiene, Food & Hydration,
/// and Pain & Self-Care educational guides.
class CareCategoryScreen extends StatelessWidget {
  const CareCategoryScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.articles,
    this.disclaimerText =
        'Educational wellness information only — not medical advice or diagnosis.',
  });

  final String title;
  final String subtitle;
  final List<CareArticle> articles;
  final String disclaimerText;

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
              // Header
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
                          Text(title, style: textTheme.headlineSmall),
                          Text(
                            subtitle,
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
                          FleuviTagPill(
                            label: disclaimerText,
                            icon: Icons.verified_user_outlined,
                            backgroundColor: AppColors.cream,
                            textColor: AppColors.plumMuted,
                          ),
                          const SizedBox(height: 16),
                          ...articles.map(
                            (article) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _ArticleCard(article: article),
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

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final CareArticle article;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      color: article.isWarning ? AppColors.blushMist : AppColors.pureWhite,
      borderColor: article.isWarning
          ? AppColors.blushRose.withValues(alpha: 0.65)
          : AppColors.hairline,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FleuviIconBadge(
                icon: article.icon,
                backgroundColor: article.isWarning
                    ? AppColors.pureWhite
                    : article.bgColor,
                iconColor: article.accentColor,
                size: 46,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(article.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(article.summary, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...article.bullets.map(
            (point) => Padding(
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
                        color: article.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.plumText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (article.safetyTip != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: article.isWarning ? AppColors.pureWhite : AppColors.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                article.safetyTip!,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.plumText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
