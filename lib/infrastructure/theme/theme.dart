import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';
import 'package:subsyra/infrastructure/theme/app_typography.dart';

export 'app_colors.dart';
export 'app_scale.dart';
export 'app_typography.dart';
export 'icons.dart';

/// NEW: Corner radius tokens used across the portal (login + dashboard).
abstract final class AppRadius {
  static const double checkbox = 4;
  static const double chip = 8;
  static const double input = 12; // inputs and buttons
  static const double card = 16;
  static const double panel =
      24; // large rounded panels (e.g. login side panel)
}

/// NEW: Shared control sizing.
abstract final class AppSizes {
  static const double controlHeight = 52; // inputs and primary buttons
  static const double minTapTarget = 44;
}

/// Central theme definition for Subsyra Web Portal.
///
/// Configures complete Material 3 themes for light (matching the reference dashboard)
/// and dark modes, with coherent typography, input fields, and surface styling.
///
/// Lines marked `UPDATED` / `NEW` were aligned with the login screen layout.
abstract final class AppTheme {
  // ---------------------------------------------------------------------------
  // Light Theme (Reference SaaS Aesthetic)
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    final ColorScheme colorScheme = ColorScheme.light(
      primary: AppColors.primaryDark,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryCharcoal,
      onPrimaryContainer: Colors.white,
      secondary: AppColors.accentOrange,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.warningContainer,
      onSecondaryContainer: AppColors.warningText,
      surface: AppColors.lightSurface,
      surfaceContainerHighest: AppColors.lightInputBackground,
      onSurface: AppColors.textPrimaryLight,
      error: AppColors.danger,
      onError: Colors.white,
      errorContainer: AppColors.dangerContainer,
      onErrorContainer: AppColors.dangerText,
      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightBorderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightScaffold,
      textTheme: AppTypography.buildTextTheme(brightness: Brightness.light),
      dividerColor: AppColors.lightBorderSubtle,
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorderSubtle,
        thickness: 1,
        space: 1,
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightScaffold,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.h2.copyWith(
          color: AppColors.textPrimaryLight,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryLight),
      ),

      // Card Theme (Crisp, subtle borders, rounded 16px)
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),

      // Input Decoration Theme (search bar, login email/password)
      // UPDATED: 52px tall, 1px black focus border, secondary-colored prefix/suffix icons.
      // Note: the login layout also turns the field background white while focused;
      // InputDecorationTheme can't express that, so do it per-widget if you want it.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightInputBackground,
        constraints: const BoxConstraints(minHeight: AppSizes.controlHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: AppTypography.r14.copyWith(color: AppColors.textHintLight),
        prefixIconColor: AppColors.textSecondaryLight,
        suffixIconColor: AppColors.textSecondaryLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.primaryDark, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
      ),

      // Elevated Button Theme (Solid dark, 52px, hover to charcoal)
      // UPDATED: min height 52, weight 600 -> 500, hover color.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(0, AppSizes.controlHeight),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              textStyle: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith<Color>(
                (states) => states.contains(WidgetState.hovered)
                    ? AppColors.primaryHover
                    : AppColors.primaryDark,
              ),
            ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimaryLight,
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          textStyle: AppTypography.r14.copyWith(fontWeight: FontWeight.w500),
        ),
      ),

      // NEW: Text links ("Forgot password?", "Request access"):
      // black, 13px medium, underlined, orange-dark on hover.
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.textPrimaryLight,
              minimumSize: const Size(0, AppSizes.minTapTarget),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: AppTypography.r13.copyWith(
                decoration: TextDecoration.underline,
              ),
              overlayColor: Colors.transparent,
            ).copyWith(
              foregroundColor: WidgetStateProperty.resolveWith<Color>(
                (states) => states.contains(WidgetState.hovered)
                    ? AppColors.accentOrangeDark
                    : AppColors.textPrimaryLight,
              ),
            ),
      ),

      // NEW: Checkbox ("Remember me"): black fill, white tick, 4px radius.
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primaryDark
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll<Color>(Colors.white),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? AppColors.primaryDark
                : AppColors.textSecondaryLight,
            width: 1.5,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.checkbox),
        ),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: AppColors.textSecondaryLight,
        size: 20,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Dark Theme
  // (Login layout was designed for light only; dark mirrors the same
  // sizing/shape updates and keeps its existing dark colors.)
  // ---------------------------------------------------------------------------
  static ThemeData get darkTheme {
    final ColorScheme colorScheme = ColorScheme.dark(
      primary: AppColors.primaryDark,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryCharcoal,
      onPrimaryContainer: Colors.white,
      secondary: AppColors.accentOrange,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.warningContainer,
      onSecondaryContainer: AppColors.warningText,
      surface: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.darkInputBackground,
      onSurface: AppColors.textPrimaryDark,
      error: AppColors.danger,
      onError: Colors.white,
      errorContainer: AppColors.dangerContainer,
      onErrorContainer: AppColors.dangerText,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkScaffold,
      textTheme: AppTypography.buildTextTheme(brightness: Brightness.dark),
      dividerColor: AppColors.darkBorderSubtle,
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorderSubtle,
        thickness: 1,
        space: 1,
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkScaffold,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.h2.copyWith(
          color: AppColors.textPrimaryDark,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryDark),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkInputBackground,
        constraints: const BoxConstraints(minHeight: AppSizes.controlHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: AppTypography.r14.copyWith(color: AppColors.textHintDark),
        prefixIconColor: AppColors.textSecondaryDark,
        suffixIconColor: AppColors.textSecondaryDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.accentOrange, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primaryDark,
          elevation: 0,
          minimumSize: const Size(0, AppSizes.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          textStyle: AppTypography.r14.copyWith(fontWeight: FontWeight.w500),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimaryDark,
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          textStyle: AppTypography.r14.copyWith(fontWeight: FontWeight.w500),
        ),
      ),

      // Text links
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.textPrimaryDark,
              minimumSize: const Size(0, AppSizes.minTapTarget),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: AppTypography.r13.copyWith(
                decoration: TextDecoration.underline,
              ),
              overlayColor: Colors.transparent,
            ).copyWith(
              foregroundColor: WidgetStateProperty.resolveWith<Color>(
                (states) => states.contains(WidgetState.hovered)
                    ? AppColors.accentOrange
                    : AppColors.textPrimaryDark,
              ),
            ),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.activeNavDark
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll<Color>(AppColors.primaryDark),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? AppColors.activeNavDark
                : AppColors.textSecondaryDark,
            width: 1.5,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.checkbox),
        ),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: AppColors.textSecondaryDark,
        size: 20,
      ),
    );
  }
}
