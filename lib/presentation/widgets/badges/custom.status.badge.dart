import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Defines the placement of the optional badge icon relative to the label text.
enum BadgeIconPosition { leading, trailing }

/// A modern, theme-driven and versatile status badge component for Subsyra.
///
/// Designed to be used across all screens for displaying statuses, tags, metric trends,
/// and badges with full customization:
/// - Configurable background and foreground colors (defaults to semantic tokens)
/// - Leading or trailing icon support with custom sizing and spacing
/// - Preset constructors for standard SaaS statuses: [CustomStatusBadge.success],
///   [CustomStatusBadge.info], [CustomStatusBadge.warning], [CustomStatusBadge.danger],
///   [CustomStatusBadge.neutral], and [CustomStatusBadge.fromStatus].
class CustomStatusBadge extends StatelessWidget {
  const CustomStatusBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.iconSize = 12.0,
    this.iconColor,
    this.iconSpacing = 4.0,
    this.iconPosition = BadgeIconPosition.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius,
    this.border,
    this.minWidth,
    this.textStyle,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.onTap,
  });

  /// Success status preset (green container, dark green text).
  const CustomStatusBadge.success({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    this.iconSize = 12.0,
    this.iconSpacing = 4.0,
    this.iconPosition = BadgeIconPosition.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius,
    this.border,
    this.minWidth,
    this.textStyle,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.onTap,
  }) : backgroundColor = AppColors.successContainer,
       textColor = AppColors.successText,
       iconColor = AppColors.successText;

  /// Info status preset (blue container, dark blue text).
  const CustomStatusBadge.info({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    this.iconSize = 12.0,
    this.iconSpacing = 4.0,
    this.iconPosition = BadgeIconPosition.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius,
    this.border,
    this.minWidth,
    this.textStyle,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.onTap,
  }) : backgroundColor = AppColors.infoContainer,
       textColor = AppColors.infoText,
       iconColor = AppColors.infoText;

  /// Warning status preset (amber container, dark orange text).
  const CustomStatusBadge.warning({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    this.iconSize = 12.0,
    this.iconSpacing = 4.0,
    this.iconPosition = BadgeIconPosition.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius,
    this.border,
    this.minWidth,
    this.textStyle,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.onTap,
  }) : backgroundColor = AppColors.warningContainer,
       textColor = AppColors.warningText,
       iconColor = AppColors.warningText;

  /// Danger status preset (red container, dark red text).
  const CustomStatusBadge.danger({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    this.iconSize = 12.0,
    this.iconSpacing = 4.0,
    this.iconPosition = BadgeIconPosition.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius,
    this.border,
    this.minWidth,
    this.textStyle,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.onTap,
  }) : backgroundColor = AppColors.dangerContainer,
       textColor = AppColors.dangerText,
       iconColor = AppColors.dangerText;

  /// Helper factory that automatically resolves standard subscription & billing statuses.
  factory CustomStatusBadge.fromStatus(
    String status, {
    Key? key,
    IconData? icon,
    Widget? iconWidget,
    double? minWidth,
    EdgeInsetsGeometry? padding,
    VoidCallback? onTap,
  }) {
    final lower = status.toLowerCase().trim();

    Color bg;
    Color fg;

    if (lower == 'active' || lower == 'paid' || lower == 'completed') {
      bg = AppColors.successContainer;
      fg = AppColors.successText;
    } else if (lower == 'renewing' ||
        lower == 'pending' ||
        lower == 'processing') {
      bg = AppColors.infoContainer;
      fg = AppColors.infoText;
    } else if (lower == 'paused' || lower == 'trial') {
      bg = AppColors.warningContainer;
      fg = AppColors.warningText;
    } else if (lower == 'cancelled' ||
        lower == 'failed' ||
        lower == 'overdue') {
      bg = AppColors.dangerContainer;
      fg = AppColors.dangerText;
    } else {
      bg = AppColors.lightInputBackground;
      fg = AppColors.textSecondaryLight;
    }

    return CustomStatusBadge(
      key: key,
      label: status,
      backgroundColor: bg,
      textColor: fg,
      icon: icon,
      iconWidget: iconWidget,
      minWidth: minWidth,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      onTap: onTap,
    );
  }

  /// Text content of the badge.
  final String label;

  /// Background surface color of the badge container.
  final Color? backgroundColor;

  /// Text color and fallback icon color.
  final Color? textColor;

  /// Optional icon displayed alongside the badge text.
  final IconData? icon;

  /// Custom icon widget overriding [icon].
  final Widget? iconWidget;

  /// Sizing for the icon (default: 12.0).
  final double iconSize;

  /// Explicit color for the icon. Defaults to [textColor].
  final Color? iconColor;

  /// Gap between icon and text label (default: 4.0).
  final double iconSpacing;

  /// Placement of the icon relative to the label (leading or trailing).
  final BadgeIconPosition iconPosition;

  /// Internal padding of the badge.
  final EdgeInsetsGeometry padding;

  /// Border radius of the badge container (default: `AppRadius.chip - 2` / 6px).
  final BorderRadius? borderRadius;

  /// Optional outline border around the badge.
  final BoxBorder? border;

  /// Minimum width constraint (useful for table alignment).
  final double? minWidth;

  /// Custom text style override for the badge label.
  final TextStyle? textStyle;

  /// Optional explicit font size override.
  final double? fontSize;

  /// Text alignment within the label container.
  final TextAlign textAlign;

  /// Optional callback invoked when the badge is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBg =
        backgroundColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveFg = textColor ?? theme.colorScheme.onSurface;
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.chip - 2);

    final resolvedTextStyle =
        (textStyle ??
                AppTypography.r10.copyWith(
                  color: effectiveFg,
                  fontWeight: FontWeight.w600,
                ))
            .copyWith(
              color: textStyle?.color ?? effectiveFg,
              fontSize: fontSize ?? textStyle?.fontSize,
            );

    Widget? renderedIcon = iconWidget;
    if (renderedIcon == null && icon != null) {
      renderedIcon = Icon(
        icon,
        size: iconSize,
        color: iconColor ?? effectiveFg,
      );
    }

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (renderedIcon != null &&
            iconPosition == BadgeIconPosition.leading) ...[
          renderedIcon,
          SizedBox(width: iconSpacing),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: textAlign,
            style: resolvedTextStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (renderedIcon != null &&
            iconPosition == BadgeIconPosition.trailing) ...[
          SizedBox(width: iconSpacing),
          renderedIcon,
        ],
      ],
    );

    Widget container = Container(
      constraints: minWidth != null
          ? BoxConstraints(minWidth: minWidth!)
          : null,
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveBorderRadius,
        border: border,
      ),
      child: content,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: effectiveBorderRadius,
        child: container,
      );
    }

    return container;
  }
}
