import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_section_header.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/care_guide.dart';
import 'data/care_content.dart';

/// Evidence-based Period Do's & Don'ts + Common Myths vs Facts screen.
class DosAndDontsScreen extends StatelessWidget {
  const DosAndDontsScreen({super.key});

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
                            "Do's, Don'ts & Myths",
                            style: textTheme.headlineSmall,
                          ),
                          Text(
                            'Evidence-based comfort guidance',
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
                          ...CareContent.doAndDontTopics.map(
                            (topic) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _DoDontCard(topic: topic),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const FleuviSectionHeader(
                            title: 'Common myths vs facts',
                            subtitle: 'Evidence-based answers, no guilt or shame',
                          ),
                          const SizedBox(height: 12),
                          ...CareContent.commonMyths.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _MythFactCard(item: item),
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

class _DoDontCard extends StatelessWidget {
  const _DoDontCard({required this.topic});

  final DoDontTopic topic;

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
                icon: topic.icon,
                backgroundColor: topic.bgColor,
                iconColor: topic.accentColor,
                size: 42,
                iconSize: 21,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(topic.title, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 14),
          const FleuviTagPill(
            label: 'Do',
            icon: Icons.check_rounded,
            backgroundColor: AppColors.sageSoft,
            textColor: AppColors.sageAccent,
          ),
          const SizedBox(height: 8),
          ...topic.dos.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• $text',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.plumText,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const FleuviTagPill(
            label: "Don't",
            icon: Icons.close_rounded,
            backgroundColor: AppColors.blushSoft,
            textColor: AppColors.blushRose,
          ),
          const SizedBox(height: 8),
          ...topic.donts.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• $text',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.plumText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MythFactCard extends StatelessWidget {
  const _MythFactCard({required this.item});

  final MythFactItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      color: AppColors.cream,
      borderColor: AppColors.creamDeep,
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FleuviTagPill(
            label: 'Myth',
            backgroundColor: AppColors.blushSoft,
            textColor: AppColors.blushRose,
          ),
          const SizedBox(height: 6),
          Text(item.myth, style: textTheme.titleSmall),
          const SizedBox(height: 10),
          const FleuviTagPill(
            label: 'Fact',
            backgroundColor: AppColors.sageSoft,
            textColor: AppColors.sageAccent,
          ),
          const SizedBox(height: 6),
          Text(
            item.fact,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.plumText),
          ),
        ],
      ),
    );
  }
}
