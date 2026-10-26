import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Model representing an individual action item or divider in [CustomMoreActionButton].
class CustomMoreActionItem<T> {
  const CustomMoreActionItem({
    required this.value,
    this.label,
    this.icon,
    this.iconData,
    this.iconSize = 16.0,
    this.iconColor,
    this.isDestructive = false,
    this.isDivider = false,
    this.enabled = true,
    this.textStyle,
    this.customChild,
    this.dividerHeight = 1.0,
    this.dividerColor,
  });

  /// Factory constructor for inserting a divider line between action groups.
  const CustomMoreActionItem.divider({
    this.dividerHeight = 1.0,
    this.dividerColor,
  })  : value = null,
        label = null,
        icon = null,
        iconData = null,
        iconSize = 16.0,
        iconColor = null,
        isDestructive = false,
        isDivider = true,
        enabled = false,
        textStyle = null,
        customChild = null;

  /// The typed value emitted when this option is selected.
  final T? value;

  /// The human-readable label text displayed on the menu item.
  final String? label;

  /// Custom icon widget (overrides [iconData]).
  final Widget? icon;

  /// Convenient IconData, FaIconData, or Widget for leading icon.
  final dynamic iconData;

  /// Size of the leading icon (default: 16.0).
  final double iconSize;

  /// Custom icon color (defaults to destructive or theme onSurface color).
  final Color? iconColor;

  /// Whether this is a destructive action (styled in danger red).
  final bool isDestructive;

  /// Whether this item represents a separator divider.
  final bool isDivider;

  /// Whether this item is interactive.
  final bool enabled;

  /// Custom text style override for the label.
  final TextStyle? textStyle;

  /// Complete widget override for the menu item content.
  final Widget? customChild;

  /// Height for divider line when [isDivider] is true.
  final double dividerHeight;

  /// Color for divider line when [isDivider] is true.
  final Color? dividerColor;
}

/// A modern, fully customizable 3-dots overflow action button and popup menu
/// designed for tables, headers, cards, and list tiles across the Subsyra platform.
///
/// Features:
/// - Generic typed value emissions (`CustomMoreActionButton<T>`).
/// - Standard 3-dots icon (`LucideIcons.moreVertical`) or horizontal dots (`LucideIcons.moreHorizontal`).
/// - Fully theme-aware popup menu overlay matching Subsyra's design tokens.
/// - Built-in support for destructive items (red danger text and icon).
/// - Divider separator support ([CustomMoreActionItem.divider]).
/// - Optional container styling (pill border, background, custom sizing).
/// - Theme-aware hover overlays and tooltips.
class CustomMoreActionButton<T> extends StatelessWidget {
  const CustomMoreActionButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = 'More options',
    this.iconData = LucideIcons.moreVertical,
    this.icon,
    this.iconSize = 18.0,
    this.iconColor,
    this.buttonWidth = 36.0,
    this.buttonHeight = 36.0,
    this.padding = EdgeInsets.zero,
    this.offset = const Offset(0, 40),
    this.elevation = 4.0,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.menuColor,
    this.menuBorderRadius,
    this.menuBorderColor,
    this.itemHeight = 40.0,
    this.iconSpacing = 10.0,
    this.destructiveColor,
    this.onOpened,
    this.onCanceled,
    this.enabled = true,
  });

  /// The list of action items and dividers rendered in the popup menu.
  final List<CustomMoreActionItem<T>> items;

  /// Callback fired when an interactive item is clicked.
  final ValueChanged<T> onSelected;

  /// Tooltip message shown on hover (default: 'More options').
  final String tooltip;

  /// Icon for the trigger button (default: `LucideIcons.moreVertical`).
  final dynamic iconData;

  /// Custom trigger icon widget (overrides [iconData]).
  final Widget? icon;

  /// Size of the trigger button icon (default: 18.0).
  final double iconSize;

  /// Color of the trigger button icon (defaults to `AppColors.textSecondaryLight`).
  final Color? iconColor;

  /// Width constraint for the trigger button (default: 36.0).
  final double buttonWidth;

  /// Height constraint for the trigger button (default: 36.0).
  final double buttonHeight;

  /// Internal padding for the trigger button.
  final EdgeInsetsGeometry padding;

  /// Offset of the dropdown menu overlay relative to the button (default: `Offset(0, 40)`).
  final Offset offset;

  /// Elevation shadow for the popup menu overlay (default: 4.0).
  final double elevation;

  /// Background color of the trigger button container.
  final Color? backgroundColor;

  /// Border radius of the trigger button container (defaults to `AppRadius.input`).
  final BorderRadius? borderRadius;

  /// Border outline for the trigger button container.
  final BoxBorder? border;

  /// Background surface color of the popup menu.
  final Color? menuColor;

  /// Border radius of the popup menu overlay (defaults to `AppRadius.input`).
  final BorderRadius? menuBorderRadius;

  /// Border outline color of the popup menu overlay (defaults to `theme.colorScheme.outline`).
  final Color? menuBorderColor;

  /// Height constraint for standard menu items (default: 40.0).
  final double itemHeight;

  /// Spacing between item icon and text label (default: 10.0).
  final double iconSpacing;

  /// Color for destructive items (defaults to `AppColors.dangerText`).
  final Color? destructiveColor;

  /// Callback fired when the popup menu is opened.
  final VoidCallback? onOpened;

  /// Callback fired when the popup menu is dismissed without a selection.
  final VoidCallback? onCanceled;

  /// Whether the button is enabled and clickable.
  final bool enabled;

  static Widget? _resolveIcon({
    Widget? customWidget,
    dynamic iconData,
    double size = 16.0,
    Color? color,
  }) {
    if (customWidget != null) return customWidget;
    if (iconData == null) return null;

    if (iconData is IconData) {
      return Icon(iconData, size: size, color: color);
    } else if (iconData is Widget) {
      return iconData;
    }
    return null;
  }

  PopupMenuEntry<T> _buildMenuItem(
    BuildContext context,
    CustomMoreActionItem<T> item,
  ) {
    if (item.isDivider) {
      return PopupMenuDivider(height: item.dividerHeight);
    }

    final theme = Theme.of(context);
    final effectiveDangerColor = destructiveColor ?? AppColors.dangerText;

    final color = item.isDestructive
        ? effectiveDangerColor
        : (item.enabled
            ? theme.colorScheme.onSurface
            : theme.colorScheme.onSurface.withValues(alpha: 0.4));

    final effectiveLeadingIcon = _resolveIcon(
      customWidget: item.icon,
      iconData: item.iconData,
      size: item.iconSize,
      color: item.iconColor ?? color,
    );

    final effectiveTextStyle = (item.textStyle ?? AppTypography.r13).copyWith(
      color: color,
      fontWeight: item.isDestructive ? FontWeight.w500 : FontWeight.w400,
    );

    Widget content = item.customChild ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (effectiveLeadingIcon != null) ...[
              effectiveLeadingIcon,
              SizedBox(width: iconSpacing),
            ],
            if (item.label != null)
              Text(
                item.label!,
                style: effectiveTextStyle,
              ),
          ],
        );

    return PopupMenuItem<T>(
      value: item.value,
      enabled: item.enabled,
      height: itemHeight,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveMenuRadius =
        menuBorderRadius ?? BorderRadius.circular(AppRadius.input);

    final effectiveTriggerIconColor =
        iconColor ?? AppColors.textSecondaryLight;

    final triggerIcon = _resolveIcon(
          customWidget: icon,
          iconData: iconData,
          size: iconSize,
          color: effectiveTriggerIconColor,
        ) ??
        Icon(
          LucideIcons.moreVertical,
          size: iconSize,
          color: effectiveTriggerIconColor,
        );

    final effectiveMenuColor = menuColor ?? theme.colorScheme.surface;
    final effectiveOutlineColor =
        menuBorderColor ?? theme.colorScheme.outline;

    Widget button = PopupMenuButton<T>(
      enabled: enabled,
      tooltip: tooltip,
      elevation: elevation,
      offset: offset,
      onOpened: onOpened,
      onCanceled: onCanceled,
      shape: RoundedRectangleBorder(
        borderRadius: effectiveMenuRadius,
        side: BorderSide(
          color: effectiveOutlineColor,
          width: 1.0,
        ),
      ),
      color: effectiveMenuColor,
      icon: triggerIcon,
      padding: padding,
      constraints: BoxConstraints(
        minWidth: buttonWidth,
        minHeight: buttonHeight,
      ),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) {
        return items.map((item) => _buildMenuItem(context, item)).toList();
      },
    );

    if (backgroundColor != null || border != null) {
      button = Container(
        width: buttonWidth,
        height: buttonHeight,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: effectiveBorderRadius,
          border: border,
        ),
        alignment: Alignment.center,
        child: button,
      );
    }

    return Theme(
      data: theme.copyWith(
        hoverColor: theme.brightness == Brightness.dark
            ? AppColors.hoverDark
            : AppColors.hoverLight,
      ),
      child: button,
    );
  }
}
