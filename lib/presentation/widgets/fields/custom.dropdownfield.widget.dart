import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable and reusable dropdown field widget for Subsyra.
///
/// Features:
/// - Rounded neutral container matching Subsyra's design tokens (`AppColors.lightInputBackground`)
/// - Integrated optional label and helper text
/// - Clean chevron indicator with configurable size and color
/// - Full customization for height, width, padding, border, and decoration
/// - Theme-driven typography and colors
class CustomDropdownField<T> extends StatelessWidget {
  const CustomDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.hintText,
    this.helperText,
    this.errorText,
    this.height = 48.0,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.icon,
    this.iconSize = 16.0,
    this.iconColor,
    this.isExpanded = true,
    this.enabled = true,
  });

  /// Current selected value of the dropdown.
  final T? value;

  /// The list of items the user can select.
  final List<DropdownMenuItem<T>> items;

  /// Callback called when the user selects an item.
  final ValueChanged<T?>? onChanged;

  /// Optional label displayed above the dropdown field.
  final String? label;

  /// Optional widget replacing plain text [label].
  final Widget? labelWidget;

  /// Placeholder text displayed when [value] is null.
  final String? hintText;

  /// Descriptive helper text displayed below the field.
  final String? helperText;

  /// Error text displayed below the field.
  final String? errorText;

  /// Total height of the dropdown field container (default: 48.0).
  final double height;

  /// Total width of the dropdown field container (default: intrinsic / expanded).
  final double? width;

  /// Internal horizontal and vertical padding.
  final EdgeInsetsGeometry padding;

  /// Background color of the container. Defaults to [AppColors.lightInputBackground].
  final Color? backgroundColor;

  /// Border radius of the container. Defaults to `BorderRadius.circular(12)`.
  final BorderRadiusGeometry? borderRadius;

  /// Optional border surrounding the container.
  final BoxBorder? border;

  /// Typography style for the selected item.
  final TextStyle? textStyle;

  /// Typography style for the [label].
  final TextStyle? labelStyle;

  /// Typography style for [hintText].
  final TextStyle? hintStyle;

  /// Trailing dropdown icon. Defaults to [LucideIcons.chevronDown].
  final Widget? icon;

  /// Size of the trailing dropdown icon (default: 16.0).
  final double iconSize;

  /// Color of the trailing dropdown icon.
  final Color? iconColor;

  /// Set to true to make the dropdown expand to fill its container.
  final bool isExpanded;

  /// Whether the dropdown is active.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveBgColor = backgroundColor ?? AppColors.lightInputBackground;
    final effectiveTextStyle =
        textStyle ??
        AppTypography.r13.copyWith(
          color: enabled
              ? AppColors.textPrimaryLight
              : AppColors.textSecondaryLight,
        );

    final field = Container(
      height: height,
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBgColor,
        borderRadius: effectiveBorderRadius,
        border:
            border ??
            (errorText != null
                ? Border.all(color: theme.colorScheme.error)
                : null),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: isExpanded,
          items: items,
          onChanged: enabled ? onChanged : null,
          style: effectiveTextStyle,
          hint: hintText != null
              ? Text(
                  hintText!,
                  style:
                      hintStyle ??
                      AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                )
              : null,
          icon:
              icon ??
              Icon(
                LucideIcons.chevronDown,
                size: iconSize,
                color: iconColor ?? AppColors.textPrimaryLight,
              ),
        ),
      ),
    );

    if (label == null &&
        labelWidget == null &&
        helperText == null &&
        errorText == null) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labelWidget != null) ...[
          labelWidget!,
          const SizedBox(height: 8),
        ] else if (label != null) ...[
          Text(
            label!,
            style:
                labelStyle ??
                AppTypography.r12.copyWith(color: AppColors.textSecondaryLight),
          ),
          const SizedBox(height: 8),
        ],
        field,
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: AppTypography.r12.copyWith(color: theme.colorScheme.error),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ],
    );
  }
}
