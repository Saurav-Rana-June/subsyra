import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable checkbox widget conforming to the Subsyra Design System.
///
/// Features:
/// - Smooth animated background & border transitions
/// - Fully theme-driven defaults using [Theme.of] and [AppColors]
/// - Customizable size, radius, active/inactive colors, border widths, and check icon
/// - Discrete tap target with configurable touch padding and ripple effect
class CustomCheckbox extends StatelessWidget {
  /// Whether the checkbox is currently checked.
  final bool value;

  /// Called when the user taps on the checkbox. If null, the checkbox is disabled.
  final ValueChanged<bool>? onChanged;

  /// Dimension (both width and height) of the checkbox square. Defaults to 18.
  final double size;

  /// Corner radius of the checkbox. Defaults to [AppRadius.checkbox] (4px).
  final BorderRadius? borderRadius;

  /// Fill color when [value] is true. Defaults to [ColorScheme.primary].
  final Color? activeColor;

  /// Color of the checkmark icon. Defaults to [ColorScheme.onPrimary].
  final Color? checkColor;

  /// Border color when [value] is false. Defaults to [ColorScheme.outline].
  final Color? borderColor;

  /// Border color when [value] is true. Defaults to [activeColor].
  final Color? activeBorderColor;

  /// Background fill when [value] is false. Defaults to [Colors.transparent].
  final Color? inactiveColor;

  /// Width of the outline border. Defaults to 1.5.
  final double borderWidth;

  /// Custom icon data to display when checked. Defaults to [Icons.check].
  final IconData checkIcon;

  /// Size of the checkmark icon. Defaults to 13.
  final double iconSize;

  /// Whether user interaction is enabled.
  final bool isEnabled;

  /// Optional accessibility tooltip.
  final String? tooltip;

  /// Hit test padding around the checkbox for comfortable tapping.
  final EdgeInsetsGeometry padding;

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 18.0,
    this.borderRadius,
    this.activeColor,
    this.checkColor,
    this.borderColor,
    this.activeBorderColor,
    this.inactiveColor,
    this.borderWidth = 1.5,
    this.checkIcon = Icons.check,
    this.iconSize = 13.0,
    this.isEnabled = true,
    this.tooltip,
    this.padding = const EdgeInsets.all(4.0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.checkbox);
    final effectiveActiveColor = activeColor ?? theme.colorScheme.primary;
    final effectiveCheckColor = checkColor ?? theme.colorScheme.onPrimary;
    final effectiveBorderColor = borderColor ?? theme.colorScheme.outline;
    final effectiveActiveBorderColor =
        activeBorderColor ?? effectiveActiveColor;
    final effectiveInactiveColor = inactiveColor ?? Colors.transparent;

    final isInteractive = isEnabled && onChanged != null;

    Widget checkbox = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeInOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: value
            ? effectiveActiveColor
            : effectiveInactiveColor,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: value ? effectiveActiveBorderColor : effectiveBorderColor,
          width: borderWidth,
        ),
      ),
      child: Center(
        child: AnimatedScale(
          scale: value ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutBack,
          child: Icon(
            checkIcon,
            size: iconSize,
            color: effectiveCheckColor,
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      checkbox = Tooltip(message: tooltip!, child: checkbox);
    }

    return InkWell(
      onTap: isInteractive ? () => onChanged!(!value) : null,
      borderRadius: effectiveRadius,
      splashColor: effectiveActiveColor.withValues(alpha: 0.12),
      highlightColor: effectiveActiveColor.withValues(alpha: 0.08),
      child: Padding(
        padding: padding,
        child: checkbox,
      ),
    );
  }
}

