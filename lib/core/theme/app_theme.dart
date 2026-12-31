import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Central theme configuration for FLEUVI.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.blushRose,
      brightness: Brightness.light,
      primary: AppColors.blushRose,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.lavenderDeep,
      onSecondary: AppColors.pureWhite,
      surface: AppColors.softWhite,
      onSurface: AppColors.plumText,
      surfaceContainerHighest: AppColors.blushSoft,
      outline: AppColors.hairline,
    );

    final baseTextTheme = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: AppColors.plumText,
      displayColor: AppColors.plumText,
    );

    final textTheme = baseTextTheme.copyWith(
      displaySmall: GoogleFonts.quicksand(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        letterSpacing: -0.3,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.quicksand(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        letterSpacing: -0.2,
        height: 1.25,
      ),
      headlineSmall: GoogleFonts.quicksand(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        height: 1.3,
      ),
      titleLarge: GoogleFonts.quicksand(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        height: 1.3,
      ),
      titleMedium: GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        height: 1.35,
      ),
      titleSmall: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        height: 1.35,
      ),
      bodyLarge: GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.plumText,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.plumMuted,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.nunito(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.plumMuted,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.quicksand(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.pureWhite,
        letterSpacing: 0.2,
      ),
      labelMedium: GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.plumText,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.softWhite,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.pureWhite,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.hairline, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.softWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      splashColor: AppColors.blushPink.withValues(alpha: 0.18),
      highlightColor: AppColors.lavender.withValues(alpha: 0.12),
    );
  }
}
