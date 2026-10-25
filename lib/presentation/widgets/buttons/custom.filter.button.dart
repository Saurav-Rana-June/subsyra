import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, theme-driven filter dropdown button component for Subsyra.
///
/// Implements Subsyra's design system:
/// - Rounded neutral pill/container with 44px default control height
/// - Top-level theme-aware surface and text colors (`theme.colorScheme.*`)
/// - Material 3 `PopupMenuButton` integration displaying an elegant dropdown menu
/// - Checkmark indicator for the currently selected filter option
/// - Fully generic (`CustomFilterButton<T>`) supporting strings, enums, or custom models.
class CustomFilterButton<T> extends StatelessWidget {
  const CustomFilterButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.value,
    this.label,
    this.icon,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.spacing = 16.0,
    this.backgroundColor,
    this.borderRadius,
    this.textStyle,
    this.iconColor,
    this.itemLabelBuilder,
    this.tooltip = '',
  });

  /// The list of selectable filter items rendered in the dropdown menu.
  final List<T> items;

  /// Callback invoked when a filter option is tapped.
  final ValueChanged<T> onSelected;

  /// The currently active/selected value.
  final T? value;

  /// Optional fixed label shown on the button face (overrides selected item display).
  final String? label;

  /// Optional leading icon displayed before the label (e.g. [LucideIcons.filter]).
  final IconData? icon;

  /// Height of the filter button container (default: 44.0).
  final double height;

  /// Internal padding of the button container.
  final EdgeInsetsGeometry padding;

  /// Spacing between the text label and the trailing chevron icon.
  final double spacing;

  /// Background surface color of the button (defaults to `theme.colorScheme.surfaceContainerHighest`).
  final Color? backgroundColor;

  /// Border radius of the button and menu overlay (defaults to `AppRadius.input`).
  final BorderRadius? borderRadius;

  /// Text style for the button label.
  final TextStyle? textStyle;

  /// Color of leading icon and trailing chevron.
  final Color? iconColor;

  /// Optional builder to convert each item of type [T] to a human-readable display string.
  final String Function(T item)? itemLabelBuilder;

  /// Tooltip message for the dropdown button (empty string disables default tooltip).
  final String tooltip;

  String _formatItem(T item) {
    if (itemLabelBuilder != null) {
      return itemLabelBuilder!(item);
    }
    return item.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveBg =
        backgroundColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveTextStyle = textStyle ??
        AppTypography.r12.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        );
    final effectiveIconColor = iconColor ?? theme.colorScheme.onSurface;

    final String displayLabel =
        label ?? (value != null ? _formatItem(value as T) : 'Filter');

    return Theme(
      data: theme.copyWith(
        hoverColor: theme.brightness == Brightness.dark
            ? AppColors.hoverDark
            : AppColors.hoverLight,
      ),
      child: PopupMenuButton<T>(
        onSelected: onSelected,
        initialValue: value,
        tooltip: tooltip,
        elevation: 4,
        offset: Offset(0, height + 4),
        shape: RoundedRectangleBorder(
          borderRadius: effectiveBorderRadius,
          side: BorderSide(
            color: theme.colorScheme.outline,
            width: 1.0,
          ),
        ),
        color: theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        itemBuilder: (BuildContext context) {
          return items.map((T item) {
            final isSelected = item == value;
            final itemText = _formatItem(item);

            return PopupMenuItem<T>(
              value: item,
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    itemText,
                    style: AppTypography.r13.copyWith(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 12),
                    Icon(
                      LucideIcons.check,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            );
          }).toList();
        },
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveBg,
            borderRadius: effectiveBorderRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: effectiveIconColor,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                displayLabel,
                style: effectiveTextStyle,
              ),
              SizedBox(width: spacing),
              Icon(
                LucideIcons.chevronDown,
                size: 14,
                color: effectiveIconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
