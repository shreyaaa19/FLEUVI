import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Soft pastel vector mini-illustration for Care Hub hero banner.
class CareHubIllustration extends StatelessWidget {
  const CareHubIllustration({super.key, this.size = 94});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CareHubPainter()),
    );
  }
}

class _CareHubPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Soft layered circles
    canvas.drawCircle(
      c,
      r * 0.96,
      Paint()..color = AppColors.pureWhite.withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      c + Offset(r * 0.14, -r * 0.12),
      r * 0.56,
      Paint()..color = AppColors.lavenderSoft.withValues(alpha: 0.92),
    );

    // Gentle heart-leaf emblem
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + math.pi / 4;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -r * 0.24),
          width: r * 0.30,
          height: r * 0.44,
        ),
        Paint()
          ..color = (i.isEven ? AppColors.blushPink : AppColors.lavender)
              .withValues(alpha: 0.65),
      );
      canvas.restore();
    }

    canvas.drawCircle(
      c,
      r * 0.16,
      Paint()..color = AppColors.pureWhite,
    );
    canvas.drawCircle(
      c,
      r * 0.08,
      Paint()..color = AppColors.blushRose.withValues(alpha: 0.8),
    );

    // Sparkles
    final dot = Paint()..color = AppColors.blushRose.withValues(alpha: 0.55);
    canvas.drawCircle(c + Offset(-r * 0.56, -r * 0.34), r * 0.06, dot);
    canvas.drawCircle(
      c + Offset(r * 0.54, r * 0.36),
      r * 0.055,
      Paint()..color = AppColors.lavenderDeep.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
