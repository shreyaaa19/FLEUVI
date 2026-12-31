import 'package:flutter/material.dart';

/// Soft feminine pastel palette for FLEUVI:
/// Blush pink, lavender, warm cream, and soft white.
class AppColors {
  AppColors._();

  // Brand accents
  static const Color blushPink = Color(0xFFF4A7B9);
  static const Color blushRose = Color(0xFFE07A96);
  static const Color blushSoft = Color(0xFFFCE8EE);
  static const Color blushMist = Color(0xFFFFF2F6);

  static const Color lavender = Color(0xFFC9B6E4);
  static const Color lavenderDeep = Color(0xFF9175BC);
  static const Color lavenderSoft = Color(0xFFF1EBF9);

  // Neutral surfaces
  static const Color cream = Color(0xFFFFF6EE);
  static const Color creamDeep = Color(0xFFF9E9DB);
  static const Color softWhite = Color(0xFFFFFCFA);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Typography colors (soft plum is gentler than pure black)
  static const Color plumText = Color(0xFF4A3548);
  static const Color plumMuted = Color(0xFF836B80);
  static const Color plumLight = Color(0xFFA993A6);

  // Borders & shadows
  static const Color hairline = Color(0xFFF2E2E7);
  static const Color shadowTint = Color(0x18B57C92);

  // Gentle pastel tints reserved for upcoming feature categories
  static const Color peachSoft = Color(0xFFFCEADF);
  static const Color peachAccent = Color(0xFFD88D68);
  static const Color sageSoft = Color(0xFFEAF5EE);
  static const Color sageAccent = Color(0xFF6B9E82);
  static const Color skySoft = Color(0xFFE9F2FA);
  static const Color skyAccent = Color(0xFF6B94B8);

  // Signature hero gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFCE4EC),
      Color(0xFFF4E6FA),
      Color(0xFFFFF4EA),
    ],
  );

  // Soft page backdrop wash
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFF7F9),
      softWhite,
      Color(0xFFFFFAF6),
    ],
  );

  // Primary pill button gradient
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFE886A1),
      Color(0xFFC59BD9),
    ],
  );
}
