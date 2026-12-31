import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Cute minimalist lotus-drop emblem for FLEUVI.
/// Drawn cleanly in Flutter so it stays razor sharp on every Android screen.
class FleuviBrandMark extends StatelessWidget {
  const FleuviBrandMark({
    super.key,
    this.size = 44,
    this.showBadge = true,
  });

  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final mark = CustomPaint(
      size: Size.square(showBadge ? size * 0.62 : size),
      painter: _FleuviEmblemPainter(),
    );

    if (!showBadge) return mark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFDE8EF),
            Color(0xFFEFE6FA),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: AppColors.pureWhite,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowTint,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Center(child: mark),
    );
  }
}

class _FleuviEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft lavender outer glow halo
    final haloPaint = Paint()
      ..color = AppColors.lavender.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.54), w * 0.42, haloPaint);

    // Left soft petal
    final leftPetal = Path()
      ..moveTo(w * 0.5, h * 0.86)
      ..quadraticBezierTo(w * 0.06, h * 0.72, w * 0.16, h * 0.34)
      ..quadraticBezierTo(w * 0.38, h * 0.40, w * 0.5, h * 0.86)
      ..close();
    canvas.drawPath(
      leftPetal,
      Paint()..color = AppColors.lavender.withValues(alpha: 0.9),
    );

    // Right soft petal
    final rightPetal = Path()
      ..moveTo(w * 0.5, h * 0.86)
      ..quadraticBezierTo(w * 0.94, h * 0.72, w * 0.84, h * 0.34)
      ..quadraticBezierTo(w * 0.62, h * 0.40, w * 0.5, h * 0.86)
      ..close();
    canvas.drawPath(
      rightPetal,
      Paint()..color = AppColors.blushPink.withValues(alpha: 0.95),
    );

    // Center drop (your flow)
    final centerDrop = Path()
      ..moveTo(w * 0.5, h * 0.10)
      ..cubicTo(w * 0.72, h * 0.40, w * 0.76, h * 0.66, w * 0.5, h * 0.86)
      ..cubicTo(w * 0.24, h * 0.66, w * 0.28, h * 0.40, w * 0.5, h * 0.10)
      ..close();
    final dropPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEA8BA5),
          Color(0xFFC295D9),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(centerDrop, dropPaint);

    // Little cream sparkle dot (your glow)
    final sparklePaint = Paint()..color = AppColors.pureWhite;
    canvas.drawCircle(Offset(w * 0.43, h * 0.46), w * 0.065, sparklePaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.18), w * 0.055, sparklePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
