import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step 2: Optional preferred name. Real name is never required.
class PersonalisationStep extends StatefulWidget {
  const PersonalisationStep({
    super.key,
    required this.initialName,
    required this.onNameChanged,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
  });

  final String? initialName;
  final ValueChanged<String?> onNameChanged;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  @override
  State<PersonalisationStep> createState() => _PersonalisationStepState();
}

class _PersonalisationStepState extends State<PersonalisationStep> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleContinue() {
    FocusScope.of(context).unfocus();
    widget.onNameChanged(_controller.text);
    widget.onNext();
  }

  void _handleSkip() {
    FocusScope.of(context).unfocus();
    widget.onSkip();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingScaffold(
      stepIndex: 1,
      stepLabel: 'Step 1 of 5 • Optional',
      onBack: widget.onBack,
      onSkip: _handleSkip,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FleuviButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            expand: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            onPressed: _handleContinue,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _handleSkip,
            child: Text(
              'Skip for now',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.plumMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          const OnboardingStepEmblem(
            icon: Icons.favorite_outline_rounded,
            backgroundColor: AppColors.blushSoft,
            accentColor: AppColors.blushRose,
          ),
          const SizedBox(height: 22),
          Text(
            'What should we call you?',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Choose a nickname, first name, or anything that feels cozy. '
            'Your real name is never required.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 26),
          FleuviCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferred name (optional)',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.plumMuted,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 30,
                  textInputAction: TextInputAction.done,
                  onChanged: widget.onNameChanged,
                  onSubmitted: (_) => _handleContinue(),
                  style: textTheme.titleMedium,
                  decoration: InputDecoration(
                    hintText: 'e.g., Maya, Sunshine, or leave blank',
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: AppColors.plumLight,
                    ),
                    filled: true,
                    fillColor: AppColors.blushMist,
                    counterStyle: textTheme.bodySmall?.copyWith(
                      color: AppColors.plumLight,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: AppColors.blushPink,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const FleuviTagPill(
            label: 'Stored privately on your phone only',
            icon: Icons.lock_outline_rounded,
            backgroundColor: AppColors.lavenderSoft,
            textColor: AppColors.lavenderDeep,
          ),
        ],
      ),
    );
  }
}
