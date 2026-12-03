import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Expressive type stack: Space Grotesk (display) + Manrope (UI body).
abstract final class AppTypography {
  static TextTheme textTheme() {
    final display = GoogleFonts.spaceGroteskTextTheme();
    final body = GoogleFonts.manropeTextTheme();

    return body.copyWith(
      displayLarge: display.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: AppColors.ink,
        height: 1.1,
      ),
      displayMedium: display.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.ink,
        height: 1.15,
      ),
      displaySmall: display.displaySmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: AppColors.ink,
      ),
      headlineLarge: display.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: AppColors.ink,
        fontSize: 32,
      ),
      headlineMedium: display.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: AppColors.ink,
        fontSize: 26,
      ),
      headlineSmall: display.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        fontSize: 22,
      ),
      titleLarge: body.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        fontSize: 20,
      ),
      titleMedium: body.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        fontSize: 16,
        letterSpacing: 0.1,
      ),
      titleSmall: body.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.inkMuted,
        fontSize: 14,
        letterSpacing: 0.2,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
        fontSize: 16,
        height: 1.45,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.inkMuted,
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.inkFaint,
        fontSize: 12,
        height: 1.4,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        fontSize: 14,
        color: AppColors.ink,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        fontSize: 12,
        color: AppColors.inkMuted,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        fontSize: 11,
        color: AppColors.inkFaint,
      ),
    );
  }
}
