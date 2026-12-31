import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/subscription_info.dart';

/// Beautiful Subscription Information screen for FLEUVI.
/// Zero payments, zero billing, zero automatic charges, zero forced activation.
class SubscriptionInfoScreen extends StatelessWidget {
  const SubscriptionInfoScreen({
    super.key,
    required this.info,
  });

  final SubscriptionInfo info;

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
                      child: Text(
                        'Subscription & Free Year',
                        style: textTheme.headlineSmall,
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
                          FleuviCard(
                            gradient: AppColors.heroGradient,
                            borderRadius: 28,
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const FleuviTagPill(
                                  label: 'First 12 Months Free • No Charge',
                                  icon: Icons.card_giftcard_rounded,
                                  backgroundColor: AppColors.pureWhite,
                                  textColor: AppColors.lavenderDeep,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  info.isFreePeriodActive
                                      ? '${info.daysRemaining} days left\nin your free year'
                                      : 'Your 12-month free\nperiod has ended',
                                  style: textTheme.displaySmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Started: ${SubscriptionInfo.formatDate(info.freeStartDate)}\n'
                                  'Free through: ${SubscriptionInfo.formatDate(info.freeEndDate)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.plumText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          FleuviCard(
                            color: AppColors.sageSoft,
                            borderColor:
                                AppColors.sageAccent.withValues(alpha: 0.4),
                            showShadow: false,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const FleuviIconBadge(
                                  icon: Icons.verified_outlined,
                                  backgroundColor: AppColors.pureWhite,
                                  iconColor: AppColors.sageAccent,
                                  size: 42,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No payments, billing, or automatic charges '
                                    'are enabled. FLEUVI will never activate a '
                                    'paid subscription without your clear consent.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.plumText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Future optional Premium ideas',
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Placeholder only — nothing is for sale right now.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          const _PlaceholderFeatureCard(
                            icon: Icons.auto_awesome_outlined,
                            bg: AppColors.lavenderSoft,
                            accent: AppColors.lavenderDeep,
                            title: 'Extended cycle reflections',
                            subtitle: 'Longer personal pattern summaries (planned later).',
                          ),
                          const SizedBox(height: 10),
                          const _PlaceholderFeatureCard(
                            icon: Icons.palette_outlined,
                            bg: AppColors.blushSoft,
                            accent: AppColors.blushRose,
                            title: 'Extra pastel themes',
                            subtitle: 'Additional gentle color themes & icons (planned later).',
                          ),
                          const SizedBox(height: 10),
                          const _PlaceholderFeatureCard(
                            icon: Icons.picture_as_pdf_outlined,
                            bg: AppColors.cream,
                            accent: AppColors.peachAccent,
                            title: 'Printable doctor visit summary',
                            subtitle: 'Formatted PDF summary of your own logs (planned later).',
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

class _PlaceholderFeatureCard extends StatelessWidget {
  const _PlaceholderFeatureCard({
    required this.icon,
    required this.bg,
    required this.accent,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color bg;
  final Color accent;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          FleuviIconBadge(
            icon: icon,
            backgroundColor: bg,
            iconColor: accent,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
          const FleuviTagPill(
            label: 'Later',
            backgroundColor: AppColors.blushMist,
            textColor: AppColors.plumMuted,
          ),
        ],
      ),
    );
  }
}
