import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/fields/custom.textfield.widget.dart';

/// A modern, fully customizable, and reusable search bar component for Subsyra.
///
/// Features:
/// - Clean search input with configurable width, height, and content padding
/// - Leading search icon (customizable iconData, widget, color, size)
/// - Optional clear button (shows clear icon when text is present)
/// - Theme-driven default styling matching [AppColors.lightInputBackground] and [AppRadius.input]
/// - Full customization hooks for styling, hints, focus nodes, borders, and callbacks.
class CustomSearchBarWidget extends StatelessWidget {
  const CustomSearchBarWidget({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.hintText = 'Search...',
    this.width,
    this.height,
    this.hintStyle,
    this.style,
    this.fillColor,
    this.borderRadius,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.focusedBorderColor,
    this.prefixIconData = LucideIcons.search,
    this.prefixIcon,
    this.prefixIconSize = 16.0,
    this.prefixIconColor,
    this.prefixIconConstraints = const BoxConstraints(
      minWidth: 40,
      minHeight: 44,
    ),
    this.suffixIcon,
    this.showClearButton = false,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.focusNode,
    this.inputFormatters,
    this.textInputAction = TextInputAction.search,
    this.onTap,
  });

  /// Optional controller to manage search query text.
  final TextEditingController? controller;

  /// Callback triggered whenever search text changes.
  final ValueChanged<String>? onChanged;

  /// Callback triggered when user submits via keyboard action.
  final ValueChanged<String>? onSubmitted;

  /// Callback triggered when the clear button is pressed.
  final VoidCallback? onClear;

  /// Placeholder hint text (defaults to 'Search...').
  final String hintText;

  /// Optional fixed width for the search bar container.
  final double? width;

  /// Optional fixed height for the search bar container.
  final double? height;

  /// Text style for placeholder hint text.
  final TextStyle? hintStyle;

  /// Text style for typed input characters.
  final TextStyle? style;

  /// Container background fill color. Defaults to [AppColors.lightInputBackground].
  final Color? fillColor;

  /// Corner radius of the search bar. Defaults to [BorderRadius.circular(AppRadius.input)].
  final BorderRadius? borderRadius;

  /// Base input border override.
  final InputBorder? border;

  /// Enabled input border override.
  final InputBorder? enabledBorder;

  /// Focused input border override.
  final InputBorder? focusedBorder;

  /// Outline color when the search bar is focused.
  final Color? focusedBorderColor;

  /// Leading search icon data (defaults to [LucideIcons.search]).
  final dynamic prefixIconData;

  /// Custom leading search widget (overrides [prefixIconData]).
  final Widget? prefixIcon;

  /// Size of the prefix search icon (default: 16.0).
  final double prefixIconSize;

  /// Color of the prefix search icon. Defaults to [AppColors.textSecondaryLight].
  final Color? prefixIconColor;

  /// Box constraints for the prefix icon container.
  final BoxConstraints prefixIconConstraints;

  /// Custom suffix widget override.
  final Widget? suffixIcon;

  /// Whether to render a clear button when text is present (default: false).
  final bool showClearButton;

  /// Internal padding for text and icons.
  final EdgeInsetsGeometry contentPadding;

  /// Whether to automatically focus the input on mount.
  final bool autofocus;

  /// Whether the search bar is interactable.
  final bool enabled;

  /// Whether the input is read-only.
  final bool readOnly;

  /// Focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Optional formatters for input text.
  final List<TextInputFormatter>? inputFormatters;

  /// Keyboard action type (defaults to [TextInputAction.search]).
  final TextInputAction textInputAction;

  /// Optional tap callback on the search bar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveFillColor = fillColor ??
        (isDark
            ? theme.colorScheme.surfaceContainerHighest
            : AppColors.lightInputBackground);

    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);

    final effectiveHintStyle = hintStyle ??
        AppTypography.r13.copyWith(
          color: AppColors.textHintLight,
        );

    final effectiveStyle = style ??
        AppTypography.r13.copyWith(
          color: theme.colorScheme.onSurface,
        );

    final effectivePrefixColor = prefixIconColor ?? AppColors.textSecondaryLight;

    Widget? resolvedSuffix = suffixIcon;
    if (resolvedSuffix == null && showClearButton && controller != null) {
      resolvedSuffix = ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller!,
        builder: (context, value, _) {
          if (value.text.isEmpty) return const SizedBox.shrink();
          return InkWell(
            onTap: () {
              controller!.clear();
              if (onChanged != null) onChanged!('');
              if (onClear != null) onClear!();
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                LucideIcons.x,
                size: 14,
                color: effectivePrefixColor,
              ),
            ),
          );
        },
      );
    }

    Widget searchField = CustomTextField(
      controller: controller,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      readOnly: readOnly,
      hintText: hintText,
      hintStyle: effectiveHintStyle,
      style: effectiveStyle,
      fillColor: effectiveFillColor,
      borderRadius: effectiveBorderRadius,
      border: border,
      enabledBorder: enabledBorder,
      focusedBorder: focusedBorder,
      focusedBorderColor: focusedBorderColor,
      prefixIconData: prefixIconData,
      prefixIcon: prefixIcon,
      prefixIconSize: prefixIconSize,
      prefixIconColor: effectivePrefixColor,
      prefixIconConstraints: prefixIconConstraints,
      suffixIcon: resolvedSuffix,
      contentPadding: contentPadding,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
    );

    if (height != null) {
      searchField = SizedBox(
        height: height,
        child: searchField,
      );
    }

    if (width != null) {
      return SizedBox(
        width: width,
        child: searchField,
      );
    }

    return searchField;
  }
}

/// Convenience alias for [CustomSearchBarWidget].
typedef CustomSearchBar = CustomSearchBarWidget;
