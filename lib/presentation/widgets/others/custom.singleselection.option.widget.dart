import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Single option model for [CustomSingleSelectionOptionWidget].
class SingleSelectionOption<T> {
  const SingleSelectionOption({
    required this.value,
    required this.label,
    this.tooltip,
  });

  final T value;
  final String label;
  final String? tooltip;
}

/// A modern, fully customizable single-selection chip group widget for Subsyra.
///
/// Features:
/// - Supports selecting exactly one option from a set (e.g. Email notification templates)
/// - Configurable selected/unselected background, foreground, border, and radius
/// - Responsive wrap flow with customizable horizontal and vertical spacing
/// - Built-in optional section label and helper text
class CustomSingleSelectionOptionWidget<T> extends StatelessWidget {
  const CustomSingleSelectionOptionWidget({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.helperText,
    this.spacing = 8.0,
    this.runSpacing = 8.0,
    this.chipHeight = 40.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.borderRadius,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.selectedBorder,
    this.unselectedBorder,
    this.textStyle,
  });

  /// The list of options to render.
  final List<SingleSelectionOption<T>> options;

  /// Currently selected value.
  final T selectedValue;

  /// Callback when a new option is chosen.
  final ValueChanged<T> onChanged;

  /// Optional label placed above the options.
  final String? label;

  /// Optional widget replacing plain text [label].
  final Widget? labelWidget;

  /// Optional helper text placed below the options.
  final String? helperText;

  /// Horizontal spacing between chips.
  final double spacing;

  /// Vertical spacing between chip rows.
  final double runSpacing;

  /// Height of each individual chip (default: 40.0).
  final double chipHeight;

  /// Internal horizontal and vertical padding of each chip.
  final EdgeInsetsGeometry padding;

  /// Border radius of each chip (defaults to `BorderRadius.circular(12)`).
  final BorderRadiusGeometry? borderRadius;

  /// Background color of selected chips (defaults to [AppColors.primaryDark]).
  final Color? selectedBackgroundColor;

  /// Background color of unselected chips (defaults to `AppColors.lightInputBackground`).
  final Color? unselectedBackgroundColor;

  /// Text color of selected chips (defaults to [AppColors.lightSurface]).
  final Color? selectedForegroundColor;

  /// Text color of unselected chips (defaults to [AppColors.textPrimaryLight]).
  final Color? unselectedForegroundColor;

  /// Border of selected chips.
  final BoxBorder? selectedBorder;

  /// Border of unselected chips.
  final BoxBorder? unselectedBorder;

  /// Text typography style for chip labels.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveSelectedBg =
        selectedBackgroundColor ?? AppColors.primaryDark;
    final effectiveUnselectedBg =
        unselectedBackgroundColor ?? AppColors.lightInputBackground;
    final effectiveSelectedFg =
        selectedForegroundColor ?? AppColors.lightSurface;
    final effectiveUnselectedFg =
        unselectedForegroundColor ?? AppColors.textPrimaryLight;

    final chips = Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: options.map((option) {
        final isSelected = selectedValue == option.value;

        Widget chip = InkWell(
          onTap: () => onChanged(option.value),
          borderRadius: effectiveBorderRadius as BorderRadius?,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: chipHeight,
            padding: padding,
            decoration: BoxDecoration(
              color: isSelected ? effectiveSelectedBg : effectiveUnselectedBg,
              borderRadius: effectiveBorderRadius,
              border: isSelected ? selectedBorder : unselectedBorder,
            ),
            alignment: Alignment.center,
            child: Text(
              option.label,
              style: (textStyle ?? AppTypography.r12).copyWith(
                fontWeight: FontWeight.w500,
                color: isSelected ? effectiveSelectedFg : effectiveUnselectedFg,
              ),
            ),
          ),
        );

        if (option.tooltip != null) {
          chip = Tooltip(message: option.tooltip!, child: chip);
        }

        return chip;
      }).toList(),
    );

    if (label == null && labelWidget == null && helperText == null) {
      return chips;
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
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
        ],
        chips,
        if (helperText != null) ...[
          const SizedBox(height: 6),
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
