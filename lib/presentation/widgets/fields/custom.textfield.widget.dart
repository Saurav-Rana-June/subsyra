import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable and reusable text field component for Subsyra.
///
/// Features:
/// - Uses FontAwesome / AppIcons iconography for inputs
/// - Supports both direct `IconData` (`prefixIconData`, `suffixIconData`) and full `Widget` overrides
/// - Rounded neutral container (`AppColors.lightInputBackground`)
/// - Poppins typography with crisp hierarchy
/// - Integrated top label or custom label header
/// - Comprehensive customization hooks for validation, formatters, and colors.
class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.labelWidget,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIconData,
    this.suffixIconData,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixIconSize = 18,
    this.suffixIconSize = 18,
    this.prefixIconColor,
    this.suffixIconColor,
    this.prefixIconConstraints,
    this.suffixIconConstraints,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.hintStyle,
    this.labelStyle,
    this.fillColor,
    this.filled = true,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.borderRadius,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.focusedBorderColor,
    this.contentPadding,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.focusNode,
    this.inputFormatters,
    this.autovalidateMode,
    this.bottomSpacing,
    this.showSuggestions = false,
    this.suggestions = const [],
    this.onSuggestionSelected,
    this.suggestionItemBuilder,
    this.suggestionsMaxHeight = 180.0,
    this.suggestionsDecoration,
  });

  /// Optional controller to manage text value.
  final TextEditingController? controller;

  /// Initial value if no controller is supplied.
  final String? initialValue;

  /// Simple string label displayed above the text field.
  final String? label;

  /// Custom widget displayed above the text field (overrides [label]).
  final Widget? labelWidget;

  /// Placeholder hint text displayed when input is empty.
  final String? hintText;

  /// Helper text displayed beneath the field.
  final String? helperText;

  /// Explicit error message text.
  final String? errorText;

  /// Convenient FontAwesome or Flutter icon data for field prefix (e.g. `AppIcons.email`, `FontAwesomeIcons.envelope`).
  final dynamic prefixIconData;

  /// Convenient FontAwesome or Flutter icon data for field suffix (e.g. `AppIcons.eye`, `FontAwesomeIcons.eye`).
  final dynamic suffixIconData;

  /// Custom leading widget (overrides [prefixIconData]).
  final Widget? prefixIcon;

  /// Custom trailing widget (overrides [suffixIconData]).
  final Widget? suffixIcon;

  /// Custom size for the prefix icon (default: 16).
  final double? prefixIconSize;

  /// Custom size for the suffix icon (default: 16).
  final double? suffixIconSize;

  /// Custom color for the prefix icon.
  final Color? prefixIconColor;

  /// Custom color for the suffix icon.
  final Color? suffixIconColor;

  /// Constraints for the prefix icon container (default: 46x46).
  final BoxConstraints? prefixIconConstraints;

  /// Constraints for the suffix icon container (default: 46x46).
  final BoxConstraints? suffixIconConstraints;

  /// Custom inline prefix widget.
  final Widget? prefix;

  /// Custom inline suffix widget.
  final Widget? suffix;

  /// Input keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button type (e.g. `TextInputAction.next`, `TextInputAction.done`).
  final TextInputAction? textInputAction;

  /// Capitalization behavior.
  final TextCapitalization textCapitalization;

  /// Text style for typed content.
  final TextStyle? style;

  /// Text style for the hint text.
  final TextStyle? hintStyle;

  /// Text style for the top label.
  final TextStyle? labelStyle;

  /// Container background fill color.
  final Color? fillColor;

  /// Whether the input container is filled.
  final bool filled;

  /// Whether the input obscures typed characters.
  final bool obscureText;

  /// Whether the field is interactable.
  final bool enabled;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether to auto-focus on render.
  final bool autofocus;

  /// Maximum visible lines.
  final int? maxLines;

  /// Minimum visible lines.
  final int? minLines;

  /// Maximum character count.
  final int? maxLength;

  /// Custom border radius for the field container.
  final BorderRadius? borderRadius;

  /// Base border override.
  final InputBorder? border;

  /// Enabled border override.
  final InputBorder? enabledBorder;

  /// Focused border override.
  final InputBorder? focusedBorder;

  /// Error border override.
  final InputBorder? errorBorder;

  /// Focused error border override.
  final InputBorder? focusedErrorBorder;

  /// Focus outline color when default border is used.
  final Color? focusedBorderColor;

  /// Internal padding for text and icons.
  final EdgeInsetsGeometry? contentPadding;

  /// Validation logic.
  final FormFieldValidator<String>? validator;

  /// Triggered on every keystroke.
  final ValueChanged<String>? onChanged;

  /// Triggered on keyboard action submit.
  final ValueChanged<String>? onFieldSubmitted;

  /// Triggered when the field is tapped.
  final VoidCallback? onTap;

  /// Focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Input formatters (regex, length limits, etc.).
  final List<TextInputFormatter>? inputFormatters;

  /// Autovalidate behavior.
  final AutovalidateMode? autovalidateMode;

  /// Spacing below the field (default `null`).
  final double? bottomSpacing;

  /// Whether to display the suggestions box beneath the input field.
  final bool showSuggestions;

  /// List of suggestion strings displayed in the dropdown box.
  final List<String> suggestions;

  /// Callback invoked when a user taps a suggestion item.
  final ValueChanged<String>? onSuggestionSelected;

  /// Optional custom builder for suggestion items.
  final Widget Function(BuildContext context, String suggestion)?
      suggestionItemBuilder;

  /// Maximum height for the suggestions scrollable box.
  final double suggestionsMaxHeight;

  /// Optional decoration override for the suggestions box container.
  final BoxDecoration? suggestionsDecoration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveFillColor =
        fillColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveFocusedBorderColor =
        focusedBorderColor ?? theme.colorScheme.primary;
    final defaultIconColor = AppColors.textMutedLight;

    final effectiveInputStyle =
        style ?? AppTypography.r14.copyWith(color: theme.colorScheme.onSurface);

    final effectiveHintStyle =
        hintStyle ?? AppTypography.r14.copyWith(color: AppColors.textHintLight);

    final effectiveLabelStyle =
        labelStyle ??
        AppTypography.r13.copyWith(color: theme.colorScheme.onSurface);

    final prefixConstraints =
        prefixIconConstraints ??
        const BoxConstraints(minWidth: 46, minHeight: 46);

    final suffixConstraints =
        suffixIconConstraints ??
        const BoxConstraints(minWidth: 46, minHeight: 46);

    // Resolve FontAwesome / IconData / Widget prefix icon
    Widget? effectivePrefixIcon = prefixIcon;
    if (effectivePrefixIcon == null && prefixIconData != null) {
      if (prefixIconData is FaIconData) {
        effectivePrefixIcon = FaIcon(
          prefixIconData as FaIconData,
          size: prefixIconSize ?? 18,
          color: prefixIconColor ?? defaultIconColor,
        );
      } else if (prefixIconData is IconData) {
        effectivePrefixIcon = Icon(
          prefixIconData as IconData,
          size: prefixIconSize ?? 18,
          color: prefixIconColor ?? defaultIconColor,
        );
      } else if (prefixIconData is Widget) {
        effectivePrefixIcon = prefixIconData as Widget;
      }
    }

    if (effectivePrefixIcon != null) {
      effectivePrefixIcon = SizedBox(
        width: prefixConstraints.minWidth,
        height: prefixConstraints.minHeight,
        child: Center(child: effectivePrefixIcon),
      );
    }

    // Resolve FontAwesome / IconData / Widget suffix icon
    Widget? effectiveSuffixIcon = suffixIcon;
    if (effectiveSuffixIcon == null && suffixIconData != null) {
      if (suffixIconData is FaIconData) {
        effectiveSuffixIcon = FaIcon(
          suffixIconData as FaIconData,
          size: suffixIconSize ?? 18,
          color: suffixIconColor ?? defaultIconColor,
        );
      } else if (suffixIconData is IconData) {
        effectiveSuffixIcon = Icon(
          suffixIconData as IconData,
          size: suffixIconSize ?? 18,
          color: suffixIconColor ?? defaultIconColor,
        );
      } else if (suffixIconData is Widget) {
        effectiveSuffixIcon = suffixIconData as Widget;
      }
    }

    if (effectiveSuffixIcon != null && effectiveSuffixIcon is! IconButton) {
      effectiveSuffixIcon = SizedBox(
        width: suffixConstraints.minWidth,
        height: suffixConstraints.minHeight,
        child: Center(child: effectiveSuffixIcon),
      );
    }

    final defaultBorder = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide.none,
    );

    final defaultFocusedBorder = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide(color: effectiveFocusedBorderColor, width: 1.2),
    );

    final defaultErrorBorder = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide(color: theme.colorScheme.error, width: 1.0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label Section
        if (labelWidget != null) ...[
          labelWidget!,
          Spacing.s8.h,
        ] else if (label != null) ...[
          Text(label!, style: effectiveLabelStyle),
          Spacing.s8.h,
        ],

        // Input Field
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          style: effectiveInputStyle,
          obscureText: obscureText,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          onTap: onTap,
          inputFormatters: inputFormatters,
          autovalidateMode: autovalidateMode,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: effectiveHintStyle,
            helperText: helperText,
            errorText: errorText,
            fillColor: effectiveFillColor,
            filled: filled,
            prefixIcon: effectivePrefixIcon,
            prefixIconConstraints: prefixConstraints,
            suffixIcon: effectiveSuffixIcon,
            suffixIconConstraints: suffixConstraints,
            prefix: prefix,
            suffix: suffix,
            contentPadding:
                contentPadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: border ?? defaultBorder,
            enabledBorder: enabledBorder ?? defaultBorder,
            focusedBorder: focusedBorder ?? defaultFocusedBorder,
            errorBorder: errorBorder ?? defaultErrorBorder,
            focusedErrorBorder: focusedErrorBorder ?? defaultErrorBorder,
          ),
        ),

        // Suggestion Box Widget
        if (showSuggestions && suggestions.isNotEmpty) ...[
          Spacing.s6.h,
          _buildSuggestionBox(context),
        ],

        // Optional bottom spacing
        if (bottomSpacing != null) SizedBox(height: bottomSpacing),
      ],
    );
  }

  Widget _buildSuggestionBox(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: suggestionsMaxHeight),
      decoration: suggestionsDecoration ??
          BoxDecoration(
            color: AppColors.lightSurface,
            borderRadius: BorderRadius.circular(AppRadius.input),
            border: Border.all(color: AppColors.lightBorder, width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.input),
        child: Material(
          color: Colors.transparent,
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: suggestions.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.lightBorderSubtle,
            ),
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              if (suggestionItemBuilder != null) {
                return suggestionItemBuilder!(context, suggestion);
              }
              return InkWell(
                onTap: () {
                  if (controller != null) {
                    controller!.text = suggestion;
                    controller!.selection = TextSelection.fromPosition(
                      TextPosition(offset: suggestion.length),
                    );
                  }
                  onSuggestionSelected?.call(suggestion);
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        size: 16,
                        color: AppColors.textMutedLight,
                      ),
                      Spacing.s10.w,
                      Expanded(
                        child: Text(
                          suggestion,
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
