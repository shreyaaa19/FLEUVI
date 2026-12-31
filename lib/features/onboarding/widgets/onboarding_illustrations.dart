import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Soft, dreamy blush-and-lavender botanical illustration for the Welcome screen.
/// Drawn procedurally so it stays crisp offline and on every Android screen density.
class WelcomeGlowIllustration extends StatelessWidget {
  const WelcomeGlowIllustration({super.key, this.size = 210});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _WelcomeGlowPainter()),
    );
  }
}

class _WelcomeGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Soft layered pastel aura rings
    canvas.drawCircle(
      center,
      r * 0.96,
      Paint()..color = AppColors.blushSoft.withValues(alpha: 0.65),
    );
    canvas.drawCircle(
      center + Offset(r * 0.08, -r * 0.06),
      r * 0.74,
      Paint()..color = AppColors.lavenderSoft.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      center + Offset(-r * 0.06, r * 0.04),
      r * 0.56,
      Paint()..color = AppColors.cream.withValues(alpha: 0.92),
    );

    // Delicate inner orbital ring
    canvas.drawCircle(
      center,
      r * 0.68,
      Paint()
        ..color = AppColors.pureWhite.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Gentle blooming flower petals behind crescent
    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi / 3) - math.pi / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy + r * 0.04);
      canvas.rotate(angle);
      final petalRect = Rect.fromCenter(
        center: Offset(0, -r * 0.25),
        width: r * 0.30,
        height: r * 0.44,
      );
      canvas.drawOval(
        petalRect,
        Paint()
          ..color = (i.isEven ? AppColors.blushPink : AppColors.lavender)
              .withValues(alpha: 0.48),
      );
      canvas.restore();
    }

    // Center pastel blossom drop
    final dropPath = Path()
      ..moveTo(center.dx, center.dy - r * 0.30)
      ..cubicTo(
        center.dx + r * 0.26,
        center.dy - r * 0.02,
        center.dx + r * 0.26,
        center.dy + r * 0.30,
        center.dx,
        center.dy + r * 0.34,
      )
      ..cubicTo(
        center.dx - r * 0.26,
        center.dy + r * 0.30,
        center.dx - r * 0.26,
        center.dy - r * 0.02,
        center.dx,
        center.dy - r * 0.30,
      )
      ..close();
    canvas.drawPath(
      dropPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEA8EA8),
            Color(0xFFC29ADC),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r * 0.4)),
    );

    // Inner highlight on the drop
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - r * 0.07, center.dy + r * 0.05),
        width: r * 0.08,
        height: r * 0.16,
      ),
      Paint()..color = AppColors.pureWhite.withValues(alpha: 0.65),
    );

    // Soft floating sparkles
    _drawSparkle(
      canvas,
      center + Offset(r * 0.56, -r * 0.42),
      r * 0.11,
      AppColors.blushRose.withValues(alpha: 0.65),
    );
    _drawSparkle(
      canvas,
      center + Offset(-r * 0.58, -r * 0.28),
      r * 0.085,
      AppColors.lavenderDeep.withValues(alpha: 0.55),
    );
    _drawSparkle(
      canvas,
      center + Offset(r * 0.44, r * 0.48),
      r * 0.075,
      AppColors.peachAccent.withValues(alpha: 0.65),
    );

    // Tiny floating pearl dots
    final dotPaint = Paint()..color = AppColors.pureWhite;
    canvas.drawCircle(center + Offset(-r * 0.46, r * 0.44), r * 0.045, dotPaint);
    canvas.drawCircle(center + Offset(r * 0.20, -r * 0.62), r * 0.04, dotPaint);
    canvas.drawCircle(center + Offset(-r * 0.18, r * 0.62), r * 0.032, dotPaint);
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact decorative header accent for inner onboarding steps.
class OnboardingStepEmblem extends StatelessWidget {
  const OnboardingStepEmblem({
    super.key,
    required this.icon,
    this.backgroundColor = AppColors.blushSoft,
    this.accentColor = AppColors.blushRose,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.pureWhite, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowTint,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, size: 30, color: accentColor),
    );
  }
}
