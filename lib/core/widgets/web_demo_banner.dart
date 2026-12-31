import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Subtle, elegant "Interactive Browser Demo" banner and responsive desktop
/// showcase frame used ONLY on Flutter Web (`kIsWeb`). Android never renders this.
class WebDemoFrame extends StatelessWidget {
  const WebDemoFrame({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  void _showDemoInfo() {
    final navContext = navigatorKey.currentContext;
    if (navContext == null) return;
    showDialog<void>(
      context: navContext,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Interactive Browser Demo'),
        content: Text(
          'You are previewing FLEUVI right inside your browser.\n\n'
          '• Browser storage: Anything you log stays only inside this browser '
          '(using browser local storage + Web Crypto). Please avoid entering '
          'sensitive personal health details on a shared or public computer.\n\n'
          '• Android-only features: Real background notifications, biometric '
          'fingerprint unlock, and screenshot blocking (FLAG_SECURE) require '
          'the installed Android app. The 4-digit PIN lock still works here.',
          style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: AppColors.plumText,
                height: 1.5,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.blushRose),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 560;

        final banner = Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _showDemoInfo,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFCE4EC),
                    Color(0xFFEDE4FA),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: AppColors.hairline, width: 1),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: AppColors.lavenderDeep,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Interactive Browser Demo • Data stays in this browser',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontSize: 11.5,
                              color: AppColors.plumText,
                            ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppColors.blushRose,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final appWithBanner = Column(
          children: [
            banner,
            Expanded(child: child),
          ],
        );

        if (!isWide) {
          return appWithBanner;
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFCE4EC),
                Color(0xFFF1EBF9),
                Color(0xFFFFF6EE),
              ],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              child: Container(
                width: 430,
                constraints: const BoxConstraints(maxHeight: 920),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: AppColors.pureWhite,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.plumText.withValues(alpha: 0.10),
                      blurRadius: 34,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: appWithBanner,
              ),
            ),
          ),
        );
      },
    );
  }
}
