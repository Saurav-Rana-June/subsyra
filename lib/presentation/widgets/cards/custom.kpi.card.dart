import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/badges/custom.status.badge.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';

/// A reusable KPI (Key Performance Indicator) card widget for Subsyra.
///
/// Renders a [CustomPrimaryCard] containing:
/// - An optional 40×40 icon box (top-left) with a border.
/// - An optional badge / growth indicator (top-right).
/// - A title label.
/// - A primary value display with an optional sub-value suffix.
///
/// Either pass a fully-built [icon] widget or supply [iconData] for automatic
/// wrapping.  The same applies to the badge: supply a pre-built [badge] or
/// pass [badgeText] for auto-wrapping in [CustomStatusBadge].
class CustomKpiCard extends StatelessWidget {
  const CustomKpiCard({
    super.key,
    required this.title,
    required this.value,
    this.subValue,
    this.subtitle,
    this.icon,
    this.iconData,
    this.iconSize,
    this.iconColor,
    this.iconBoxBorderColor,
    this.iconBoxBorderRadius,
    this.badge,
    this.badgeText,
    this.badgeBackgroundColor,
    this.badgeTextColor,
    this.badgePadding,
    this.width,
    this.padding,
    this.iconToTitleSpacing,
    this.titleToValueSpacing,
    this.titleStyle,
    this.valueStyle,
    this.subValueStyle,
    this.subtitleStyle,
    this.crossAxisAlignment,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.onTap,
  });

  // ── Content ──────────────────────────────────────────────────────────────

  /// Label displayed below the value.
  final String title;

  /// Primary metric value (e.g. "₹23,001").
  final String value;

  /// Optional suffix appended to [value] (e.g. " / month").
  final String? subValue;

  /// Optional secondary subtitle displayed underneath the value row
  /// (e.g. "ARR ₹1,69,44,816", "₹25,800 refunded", "Paying active subscriptions").
  final String? subtitle;

  // ── Icon ─────────────────────────────────────────────────────────────────

  /// Fully-built icon widget placed inside the 40×40 border box.
  /// Takes precedence over [iconData].
  final Widget? icon;

  /// Icon data auto-wrapped in a 40×40 bordered container.
  final IconData? iconData;

  /// Size of the icon rendered from [iconData] (default: 18).
  final double? iconSize;

  /// Color of the icon rendered from [iconData].
  final Color? iconColor;

  /// Border color of the icon box (defaults to `theme.colorScheme.outline`).
  final Color? iconBoxBorderColor;

  /// Border radius of the icon box (defaults to `AppRadius.input - 2`).
  final BorderRadius? iconBoxBorderRadius;

  // ── Badge ─────────────────────────────────────────────────────────────────

  /// Fully-built badge widget shown in the top-right corner.
  /// Takes precedence over [badgeText].
  final Widget? badge;

  /// Badge label auto-wrapped in [CustomStatusBadge].
  final String? badgeText;

  /// Background color for the auto-created [CustomStatusBadge].
  final Color? badgeBackgroundColor;

  /// Text color for the auto-created [CustomStatusBadge].
  final Color? badgeTextColor;

  /// Padding for the auto-created [CustomStatusBadge].
  final EdgeInsetsGeometry? badgePadding;

  // ── Layout ────────────────────────────────────────────────────────────────

  /// Explicit card width forwarded to [CustomPrimaryCard].
  final double? width;

  /// Card internal padding forwarded to [CustomPrimaryCard].
  final EdgeInsetsGeometry? padding;

  /// Spacing between the icon row and the title (default: 24).
  final double? iconToTitleSpacing;

  /// Spacing between the title and the value row (default: 4).
  final double? titleToValueSpacing;

  // ── Styles ────────────────────────────────────────────────────────────────

  /// Override text style for [title].
  final TextStyle? titleStyle;

  /// Override text style for [value].
  final TextStyle? valueStyle;

  /// Override text style for [subValue].
  final TextStyle? subValueStyle;

  /// Override text style for [subtitle].
  final TextStyle? subtitleStyle;

  /// Cross-axis alignment of the card column (default: [CrossAxisAlignment.start]).
  final CrossAxisAlignment? crossAxisAlignment;

  // ── Card appearance ───────────────────────────────────────────────────────

  /// Card background color.
  final Color? backgroundColor;

  /// Card border color.
  final Color? borderColor;

  /// Card border radius.
  final BorderRadius? borderRadius;

  /// Optional tap callback (makes the card tappable).
  final VoidCallback? onTap;

  // ---------------------------------------------------------------------------
  // Build helpers
  // ---------------------------------------------------------------------------

  Widget _buildIconBox(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderColor =
        iconBoxBorderColor ?? theme.colorScheme.outline;
    final effectiveBorderRadius =
        iconBoxBorderRadius ?? BorderRadius.circular(AppRadius.input - 2);

    final child =
        icon ??
        Icon(
          iconData,
          size: iconSize ?? 18,
          color: iconColor ?? theme.colorScheme.onSurface,
        );

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: effectiveBorderColor),
        borderRadius: effectiveBorderRadius,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget _buildBadge() {
    if (badge != null) return badge!;
    if (badgeText != null) {
      return CustomStatusBadge(
        label: badgeText!,
        backgroundColor: badgeBackgroundColor,
        textColor: badgeTextColor,
        padding:
            badgePadding ??
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildValueRow(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveValueStyle =
        valueStyle ??
        AppTypography.h2.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        );

    final effectiveSubValueStyle =
        subValueStyle ??
        AppTypography.r14.copyWith(color: AppColors.textSecondaryLight);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: effectiveValueStyle),
          if (subValue != null) ...[
            const SizedBox(width: 4),
            Text(subValue!, style: effectiveSubValueStyle),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasIconOrBadge =
        icon != null || iconData != null || badge != null || badgeText != null;

    final effectiveTitleStyle =
        titleStyle ??
        AppTypography.r13.copyWith(color: AppColors.textSecondaryLight);

    return CustomPrimaryCard(
      width: width,
      padding: padding ?? const EdgeInsets.all(16),
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row: icon (left) + badge (right)
          if (hasIconOrBadge)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null || iconData != null) _buildIconBox(context),
                _buildBadge(),
              ],
            ),

          SizedBox(height: iconToTitleSpacing ?? 24),

          // Title
          Text(title, style: effectiveTitleStyle),

          SizedBox(height: titleToValueSpacing ?? 4),

          // Value row
          _buildValueRow(context),

          // Subtitle (below value row)
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style:
                  subtitleStyle ??
                  AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
