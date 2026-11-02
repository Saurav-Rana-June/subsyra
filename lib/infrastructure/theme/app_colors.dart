import 'package:flutter/material.dart';

/// Semantic and palette color tokens for the Subsyra Design System.
///
/// Designed to reflect the clean, modern SaaS aesthetic from the UI reference:
/// light off-white canvas, crisp card surfaces, dark pill active items, and vibrant amber/orange accents.
///
/// Lines marked `UPDATED` / `NEW` were aligned with the login screen layout.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Primary & Brand Tokens
  // ---------------------------------------------------------------------------
  /// Deep Charcoal / Black used for primary buttons, active sidebar pill, and brand contrast
  static const Color primaryDark = Color(
    0xFF0A0A0A,
  ); // UPDATED (was 0xFF111111)
  static const Color primaryCharcoal = Color(0xFF18181B);

  /// NEW: Primary button hover state
  static const Color primaryHover = Color(0xFF2A2A2A);

  /// Vibrant Orange / Amber Accent used for charts, progress highlights, and key brand touches
  static const Color accentOrange = Color(
    0xFFFF9A2E,
  ); // UPDATED (was 0xFFFA8C16)
  static const Color accentOrangeLight = Color(0xFFFF9C38);

  /// Dark orange: link hover + orange text on white (passes 4.5:1 contrast)
  static const Color accentOrangeDark = Color(
    0xFFB45309,
  ); // UPDATED (was 0xFFD46B08)

  // ---------------------------------------------------------------------------
  // Light Theme Surfaces & Backgrounds
  // ---------------------------------------------------------------------------
  /// Main light canvas / scaffold background
  /// (the login screen sits on [lightSurface] white instead of this)
  static const Color lightScaffold = Colors.white;

  static const Color lightScaffoldSecondary = Color(0xFFF7F8FA);

  /// Card, modal, and panel background
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Sidebar background
  static const Color lightSidebar = Color(0xFFFFFFFF);

  /// Subtle card and container borders
  static const Color lightBorder = Color(
    0xFFE9EAEE,
  ); // UPDATED (was 0xFFEAECF0)
  static const Color lightBorderSubtle = Color(0xFFF0F2F5);

  /// Input background (e.g., search bar, login fields, login side panel, chips' tracks)
  static const Color lightInputBackground = Color(
    0xFFF3F4F6,
  ); // UPDATED (was 0xFFF4F5F7)

  /// Muted track for progress bars and progress placeholders
  static const Color lightProgressTrack = Color(
    0xFFF3F4F6,
  ); // UPDATED (was 0xFFF1F3F6)

  // ---------------------------------------------------------------------------
  // Dark Theme Surfaces & Backgrounds
  // ---------------------------------------------------------------------------
  static const Color darkScaffold = Color(0xFF0D0F12);
  static const Color darkSurface = Color(0xFF16191E);
  static const Color darkSidebar = Color(0xFF121418);
  static const Color darkBorder = Color(0xFF242933);
  static const Color darkBorderSubtle = Color(0xFF1D222A);
  static const Color darkInputBackground = Color(0xFF1C2027);
  static const Color darkProgressTrack = Color(0xFF222731);

  // ---------------------------------------------------------------------------
  // Typography & Content Hierarchy (Light)
  // ---------------------------------------------------------------------------
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(
    0xFF5B6070,
  ); // UPDATED (was 0xFF6B7280, now 4.5:1+ on grey fields)
  static const Color textMutedLight = Color(0xFF9CA3AF);
  static const Color textHintLight = Color(
    0xFF5B6070,
  ); // UPDATED (was 0xFFC4C9D2, failed contrast on grey fields)

  // ---------------------------------------------------------------------------
  // Typography & Content Hierarchy (Dark)
  // ---------------------------------------------------------------------------
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textMutedDark = Color(0xFF6B7280);
  static const Color textHintDark = Color(0xFF4B5563);

  // ---------------------------------------------------------------------------
  // Semantic Status Tokens (Badges & Metrics)
  // ---------------------------------------------------------------------------
  /// Success / Completed (Green)
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFF22C55E);
  static const Color successContainer = Color(0xFFE8F8EE);
  static const Color successText = Color(0xFF15803D);

  /// Warning / Pending (Amber / Orange)
  static const Color warning = Color(0xFFEA580C);
  static const Color warningLight = Color(0xFFF97316);
  static const Color warningContainer = Color(0xFFFFF0E6);
  static const Color warningText = Color(0xFFC2410C);

  /// Danger / Overdue (Red / Rose)
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFEF4444);
  static const Color dangerContainer = Color(0xFFFDE8E8);
  static const Color dangerText = Color(0xFFB91C1C);
  static const Color dangerBorder = Color(0xFFFEE2E2);

  /// Info / Metrics (Sky / Blue)
  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFF3B82F6);
  static const Color infoContainer = Color(0xFFEFF6FF);
  static const Color infoText = Color(0xFF1D4ED8);

  /// Dark badge tokens
  static const Color badgeDarkBackground = Color(0xFF1F2937);
  static const Color badgeDarkText = Color(0xFFFFFFFF);

  /// Dashed and neutral borders
  static const Color dashedBorder = Color(0xFFB9BCC6);

  /// Transparent color token
  static const Color transparent = Colors.transparent;

  /// Purple accent tokens
  static const Color accentPurpleContainer = Color(0xFFF1EEFC);
  static const Color accentPurpleText = Color(0xFF6250D6);

  /// Blue accent token
  static const Color accentBlue = Color(0xFF2A78D6);

  /// Rose / Pink accent token
  static const Color accentRose = Color(0xFFE87BA4);

  // ---------------------------------------------------------------------------
  // Hover & Active States
  // ---------------------------------------------------------------------------
  static const Color hoverLight = Color(0xFFF8F9FA);
  static const Color hoverDark = Color(0xFF1F242C);
  static const Color activeNavLight = Color(
    0xFF0A0A0A,
  ); // UPDATED (was 0xFF111111)
  static const Color activeNavDark = Color(0xFFFFFFFF);
}
