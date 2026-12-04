import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';
import 'package:subsyra/infrastructure/theme/app_scale.dart';

/// Centralized Typography tokens for the Subsyra Design System.
///
/// Configured using Google Fonts Poppins for clean, modern geometry and high legibility.
///
/// Lines marked `UPDATED` / `NEW` were aligned with the login screen layout.
abstract final class AppTypography {
  // ---------------------------------------------------------------------------
  // Scaled Primitive Typography Getters (Breakpoint Adaptive)
  // ---------------------------------------------------------------------------
  /// Main display header / Hero metric (32px responsive)
  /// UPDATED: weight 700 -> 600, letterSpacing -0.5 -> -0.32 (-0.01em)
  static TextStyle get h1 => GoogleFonts.poppins(
    fontSize: AppScale.font(32),
    fontWeight: FontWeight.w600,
    letterSpacing: -0.32,
  );

  /// Screen and major section titles (24px responsive)
  static TextStyle get h2 => GoogleFonts.poppins(
    fontSize: AppScale.font(24),
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  /// Card titles and subsection headers (20px responsive)
  static TextStyle get h3 => GoogleFonts.poppins(
    fontSize: AppScale.font(20),
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// Large callout / large body (18px responsive)
  static TextStyle get r18 => GoogleFonts.poppins(
    fontSize: AppScale.font(18),
    fontWeight: FontWeight.w500,
  );

  /// Standard body / primary label text (16px responsive)
  static TextStyle get r16 => GoogleFonts.poppins(
    fontSize: AppScale.font(16),
    fontWeight: FontWeight.w400,
  );

  /// Medium body / subtext / table cell text (14px responsive)
  static TextStyle get r14 => GoogleFonts.poppins(
    fontSize: AppScale.font(14),
    fontWeight: FontWeight.w400,
  );

  /// NEW: Intro / helper paragraphs under headings (14px, 1.6 line height)
  static TextStyle get r14Relaxed => r14.copyWith(height: 1.6);

  /// NEW: Form field labels and inline text links (13px, medium)
  static TextStyle get r13 => GoogleFonts.poppins(
    fontSize: AppScale.font(13),
    fontWeight: FontWeight.w500,
  );

  /// Sidebar / drawer nav labels (same weight as filter tabs & settings rail).
  static TextStyle get navLabel => r14;

  /// Secondary caption / timestamps / badges (12px responsive)
  static TextStyle get r12 => GoogleFonts.poppins(
    fontSize: AppScale.font(12),
    fontWeight: FontWeight.w500,
  );

  /// Micro tag / count badge typography (11px responsive)
  static TextStyle get r11 => GoogleFonts.poppins(
    fontSize: AppScale.font(11),
    fontWeight: FontWeight.w500,
  );

  /// Micro badges / uppercase category tags (10px responsive)
  static TextStyle get r10 => GoogleFonts.poppins(
    fontSize: AppScale.font(10),
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  // ---------------------------------------------------------------------------
  // Complete Material 3 TextTheme Builders
  // ---------------------------------------------------------------------------
  static TextTheme buildTextTheme({required Brightness brightness}) {
    final bool isDark = brightness == Brightness.dark;
    final Color primaryColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final Color secondaryColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final base = GoogleFonts.poppinsTextTheme();

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        letterSpacing: -0.5,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        letterSpacing: -0.5,
      ),
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primaryColor,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primaryColor,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
      ),
    );
  }
}
