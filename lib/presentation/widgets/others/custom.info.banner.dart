import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Enum representing pre-configured semantic variants for [CustomInfoBanner].
enum InfoBannerVariant {
  info,
  warning,
  danger,
  success,
  neutral,
}

/// A modern, fully customizable and reusable info/alert banner component for Subsyra.
///
/// Features:
/// - Supports semantic presets via named constructors:
///   - [CustomInfoBanner.danger] (e.g. Dunning/Payment failure alerts)
///   - [CustomInfoBanner.info] (e.g. Scheduled plan downgrade notices)
///   - [CustomInfoBanner.warning] (e.g. Grace period warnings)
///   - [CustomInfoBanner.success] (e.g. Plan updated confirmations)
/// - Configurable rounded icon pill/card container with custom backgrounds and icons
/// - Title and multi-line description with responsive typography
/// - Flexible trailing action slot (e.g. [CustomPrimaryButton], [CustomOutlinedButton], or close action)
/// - Responsive layout adaptation (neatly stacks action on very narrow viewports to avoid overflows)
/// - Comprehensive customization hooks for backgrounds, borders, radiuses, and paddings.
class CustomInfoBanner extends StatelessWidget {
  const CustomInfoBanner({
    super.key,
    this.title,
    this.description,
    this.titleWidget,
    this.descriptionWidget,
    this.child,
    this.iconData,
    this.icon,
    this.showIcon = true,
    this.iconColor,
    this.iconSize = 20.0,
    this.iconContainerSize = 44.0,
    this.iconBackgroundColor,
    this.iconBorderRadius,
    this.iconBorder,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.titleColor,
    this.descriptionColor,
    this.spacing = 16.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onClose,
  }) : variant = null;

  /// Semantic Danger / Payment Failure / Error banner preset.
  const CustomInfoBanner.danger({
    super.key,
    this.title,
    this.description,
    this.titleWidget,
    this.descriptionWidget,
    this.child,
    this.iconData = LucideIcons.alertTriangle,
    this.icon,
    this.showIcon = true,
    this.iconColor,
    this.iconSize = 20.0,
    this.iconContainerSize = 44.0,
    this.iconBackgroundColor,
    this.iconBorderRadius,
    this.iconBorder,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.titleColor,
    this.descriptionColor,
    this.spacing = 16.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onClose,
  }) : variant = InfoBannerVariant.danger;

  /// Semantic Info / Downgrade notice preset.
  const CustomInfoBanner.info({
    super.key,
    this.title,
    this.description,
    this.titleWidget,
    this.descriptionWidget,
    this.child,
    this.iconData = LucideIcons.calendar,
    this.icon,
    this.showIcon = true,
    this.iconColor,
    this.iconSize = 20.0,
    this.iconContainerSize = 44.0,
    this.iconBackgroundColor,
    this.iconBorderRadius,
    this.iconBorder,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.titleColor,
    this.descriptionColor,
    this.spacing = 16.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onClose,
  }) : variant = InfoBannerVariant.info;

  /// Semantic Warning / Grace period preset.
  const CustomInfoBanner.warning({
    super.key,
    this.title,
    this.description,
    this.titleWidget,
    this.descriptionWidget,
    this.child,
    this.iconData = LucideIcons.alertCircle,
    this.icon,
    this.showIcon = true,
    this.iconColor,
    this.iconSize = 20.0,
    this.iconContainerSize = 44.0,
    this.iconBackgroundColor,
    this.iconBorderRadius,
    this.iconBorder,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.titleColor,
    this.descriptionColor,
    this.spacing = 16.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onClose,
  }) : variant = InfoBannerVariant.warning;

  /// Semantic Success / Update confirmed preset.
  const CustomInfoBanner.success({
    super.key,
    this.title,
    this.description,
    this.titleWidget,
    this.descriptionWidget,
    this.child,
    this.iconData = LucideIcons.checkCircle,
    this.icon,
    this.showIcon = true,
    this.iconColor,
    this.iconSize = 20.0,
    this.iconContainerSize = 44.0,
    this.iconBackgroundColor,
    this.iconBorderRadius,
    this.iconBorder,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.titleStyle,
    this.descriptionStyle,
    this.titleColor,
    this.descriptionColor,
    this.spacing = 16.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onClose,
  }) : variant = InfoBannerVariant.success;

  /// Optional variant preset if specified.
  final InfoBannerVariant? variant;

  /// Primary banner header title text.
  final String? title;

  /// Subtitle or detailed description message.
  final String? description;

  /// Custom widget override for header title.
  final Widget? titleWidget;

  /// Custom widget override for description.
  final Widget? descriptionWidget;

  /// Complete body override replacing title and description column.
  final Widget? child;

  /// Convenient IconData for leading icon (e.g. [LucideIcons.alertTriangle]).
  final dynamic iconData;

  /// Custom widget override for leading icon.
  final Widget? icon;

  /// Whether to render the leading icon container (default: true).
  final bool showIcon;

  /// Color of the leading icon.
  final Color? iconColor;

  /// Size of the leading icon glyph (default: 20.0).
  final double iconSize;

  /// Width and height of the square icon container (default: 44.0).
  final double iconContainerSize;

  /// Background color of the icon container (defaults to white).
  final Color? iconBackgroundColor;

  /// Border radius of the icon container (defaults to [AppRadius.input]).
  final BorderRadius? iconBorderRadius;

  /// Border stroke around the icon container.
  final BoxBorder? iconBorder;

  /// Trailing action widget (e.g. action buttons).
  final Widget? action;

  /// Background color of the entire banner card.
  final Color? backgroundColor;

  /// Border outline color of the banner container.
  final Color? borderColor;

  /// Border outline width of the banner container.
  final double? borderWidth;

  /// Corner radius of the banner container (defaults to [AppRadius.card]).
  final BorderRadius? borderRadius;

  /// Internal padding of the banner container (default: 16.0 all around).
  final EdgeInsetsGeometry padding;

  /// External margin around the banner container.
  final EdgeInsetsGeometry? margin;

  /// Custom text style for [title].
  final TextStyle? titleStyle;

  /// Custom text style for [description].
  final TextStyle? descriptionStyle;

  /// Color override for [title].
  final Color? titleColor;

  /// Color override for [description].
  final Color? descriptionColor;

  /// Horizontal spacing between icon, content, and action (default: 16.0).
  final double spacing;

  /// Vertical alignment of row items (default: [CrossAxisAlignment.center]).
  final CrossAxisAlignment crossAxisAlignment;

  /// Optional callback to render a dismiss close icon button.
  final VoidCallback? onClose;

  Widget? _resolveIcon(Color defaultColor) {
    if (icon != null) return icon;
    if (iconData == null) return null;

    final resolvedColor = iconColor ?? defaultColor;
    if (iconData is IconData) {
      return Icon(
        iconData as IconData,
        size: iconSize,
        color: resolvedColor,
      );
    } else if (iconData is Widget) {
      return iconData as Widget;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Resolve variant defaults
    Color defaultBg;
    Color defaultTitleColor;
    Color defaultBorderColor;
    dynamic defaultIconData = iconData;

    switch (variant) {
      case InfoBannerVariant.danger:
        defaultBg = isDark
            ? AppColors.danger.withValues(alpha: 0.15)
            : AppColors.dangerContainer;
        defaultTitleColor = isDark ? AppColors.dangerLight : AppColors.dangerText;
        defaultBorderColor = AppColors.danger.withValues(alpha: 0.2);
        defaultIconData ??= LucideIcons.alertTriangle;
        break;
      case InfoBannerVariant.info:
        defaultBg = isDark
            ? AppColors.info.withValues(alpha: 0.15)
            : AppColors.infoContainer;
        defaultTitleColor = isDark ? AppColors.infoLight : AppColors.infoText;
        defaultBorderColor = AppColors.info.withValues(alpha: 0.2);
        defaultIconData ??= LucideIcons.calendar;
        break;
      case InfoBannerVariant.warning:
        defaultBg = isDark
            ? AppColors.warning.withValues(alpha: 0.15)
            : AppColors.warningContainer;
        defaultTitleColor =
            isDark ? AppColors.warningLight : AppColors.warningText;
        defaultBorderColor = AppColors.warning.withValues(alpha: 0.2);
        defaultIconData ??= LucideIcons.alertCircle;
        break;
      case InfoBannerVariant.success:
        defaultBg = isDark
            ? AppColors.success.withValues(alpha: 0.15)
            : AppColors.successContainer;
        defaultTitleColor =
            isDark ? AppColors.successLight : AppColors.successText;
        defaultBorderColor = AppColors.success.withValues(alpha: 0.2);
        defaultIconData ??= LucideIcons.checkCircle;
        break;
      case InfoBannerVariant.neutral:
      default:
        defaultBg = theme.colorScheme.surfaceContainerHighest;
        defaultTitleColor = theme.colorScheme.onSurface;
        defaultBorderColor = theme.colorScheme.outline;
        break;
    }

    final effectiveBg = backgroundColor ?? defaultBg;
    final effectiveTitleColor = titleColor ?? defaultTitleColor;
    final effectiveDescColor = descriptionColor ??
        (isDark ? theme.colorScheme.onSurfaceVariant : AppColors.textSecondaryLight);

    final effectiveIcon = _resolveIcon(effectiveTitleColor);

    final effectiveTitleStyle = (titleStyle ??
            AppTypography.r14.copyWith(
              fontWeight: FontWeight.w600,
              color: effectiveTitleColor,
            ))
        .copyWith(color: titleColor ?? effectiveTitleColor);

    final effectiveDescStyle = (descriptionStyle ??
            AppTypography.r13.copyWith(
              color: effectiveDescColor,
            ))
        .copyWith(color: descriptionColor ?? effectiveDescColor);

    final effectiveCardBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.card);
    final effectiveIconBorderRadius =
        iconBorderRadius ?? BorderRadius.circular(AppRadius.input);

    final effectiveIconBg = iconBackgroundColor ??
        (isDark ? theme.colorScheme.surface : Colors.white);

    // Build icon container
    Widget? iconWidget;
    if (showIcon && effectiveIcon != null) {
      iconWidget = Container(
        width: iconContainerSize,
        height: iconContainerSize,
        decoration: BoxDecoration(
          color: effectiveIconBg,
          borderRadius: effectiveIconBorderRadius,
          border: iconBorder,
        ),
        alignment: Alignment.center,
        child: effectiveIcon,
      );
    }

    // Build text content
    Widget textColumn;
    if (child != null) {
      textColumn = child!;
    } else {
      textColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleWidget != null)
            titleWidget!
          else if (title != null)
            Text(
              title!,
              style: effectiveTitleStyle,
            ),
          if ((title != null || titleWidget != null) &&
              (description != null || descriptionWidget != null))
            const SizedBox(height: 2),
          if (descriptionWidget != null)
            descriptionWidget!
          else if (description != null)
            Text(
              description!,
              style: effectiveDescStyle,
            ),
        ],
      );
    }

    // Build trailing action / close button
    Widget? trailingWidget = action;
    if (trailingWidget == null && onClose != null) {
      trailingWidget = InkWell(
        onTap: onClose,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            LucideIcons.x,
            size: 18,
            color: effectiveTitleColor,
          ),
        ),
      );
    }

    BoxBorder? cardBorder;
    if (borderColor != null || borderWidth != null) {
      cardBorder = Border.all(
        color: borderColor ?? defaultBorderColor,
        width: borderWidth ?? 1.0,
      );
    }

    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveCardBorderRadius,
        border: cardBorder,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 520 && trailingWidget != null;

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: crossAxisAlignment,
                  children: [
                    if (iconWidget != null) ...[
                      iconWidget,
                      SizedBox(width: spacing),
                    ],
                    Expanded(child: textColumn),
                  ],
                ),
                SizedBox(height: spacing * 0.75),
                Align(
                  alignment: Alignment.centerRight,
                  child: trailingWidget,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              if (iconWidget != null) ...[
                iconWidget,
                SizedBox(width: spacing),
              ],
              Expanded(child: textColumn),
              if (trailingWidget != null) ...[
                SizedBox(width: spacing),
                trailingWidget,
              ],
            ],
          );
        },
      ),
    );
  }
}
