import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable and reusable text button component for Subsyra.
///
/// Features:
/// - Designed for both inline link actions and toolbar text buttons
/// - Defaults to zero padding, compact density, and shrink-wrapped tap target for seamless inline alignment
/// - Top-level theme-aware surface and text colors (`theme.colorScheme.primary`)
/// - Integrated support for text underline decoration (`underline: true` or custom `decoration`)
/// - Integrated reactive loading indicator with customizable spinner size, stroke, and optional text
/// - FontAwesome, LucideIcons, or custom IconData/Widget support for leading and trailing icons
/// - Flexible dimensions: full-width (`isFullWidth`), explicit `width`/`height`, or intrinsic sizing
/// - Responsive typography scaling via [AppScale.font] and [AppTypography.r13]
/// - Comprehensive customization hooks for colors, borders, padding, and styles.
class CustomTextButton extends StatelessWidget {
  const CustomTextButton({
    super.key,
    this.text,
    this.onPressed,
    this.onLongPress,
    this.child,
    this.isLoading = false,
    this.loadingText,
    this.loadingWidget,
    this.loadingIndicatorSize = 16.0,
    this.loadingIndicatorStrokeWidth = 2.0,
    this.loadingIndicatorColor,
    this.iconData,
    this.icon,
    this.trailingIconData,
    this.trailingIcon,
    this.iconSize = 16.0,
    this.iconColor,
    this.iconSpacing = 6.0,
    this.width,
    this.height,
    this.minWidth,
    this.maxWidth,
    this.isFullWidth = false,
    this.foregroundColor,
    this.disabledForegroundColor,
    this.backgroundColor,
    this.hoverColor,
    this.splashColor,
    this.focusColor,
    this.overlayColor,
    this.splashFactory,
    this.borderRadius,

    this.borderSide,
    this.borderColor,
    this.borderWidth,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.minimumSize = Size.zero,
    this.maximumSize,
    this.materialTapTargetSize = MaterialTapTargetSize.shrinkWrap,
    this.visualDensity = VisualDensity.compact,
    this.textStyle,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.underline = false,
    this.decoration,
    this.decorationColor,
    this.decorationStyle,
    this.alignment = Alignment.center,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.clipBehavior = Clip.antiAlias,
    this.tooltip,
    this.style,
  });

  /// Button label text.
  final String? text;

  /// Callback when the button is tapped. Ignored if [isLoading] is true or [enabled] is false.
  final VoidCallback? onPressed;

  /// Callback when the button is long-pressed.
  final VoidCallback? onLongPress;

  /// Custom child widget that overrides default text and icon layout.
  final Widget? child;

  /// Whether the button is in a loading state. Displays a progress indicator and disables interactions.
  final bool isLoading;

  /// Optional label text displayed beside the loading indicator when [isLoading] is true.
  final String? loadingText;

  /// Custom loading widget override (replaces the default [CircularProgressIndicator]).
  final Widget? loadingWidget;

  /// Diameter of the default loading indicator (default: 16.0).
  final double loadingIndicatorSize;

  /// Stroke width of the default loading indicator (default: 2.0).
  final double loadingIndicatorStrokeWidth;

  /// Color of the default loading indicator (defaults to button foreground color).
  final Color? loadingIndicatorColor;

  /// Convenient IconData, FaIconData, or Widget for leading icon (e.g. `LucideIcons.arrowLeft`).
  final dynamic iconData;

  /// Custom leading widget (overrides [iconData]).
  final Widget? icon;

  /// Convenient IconData, FaIconData, or Widget for trailing icon (e.g. `LucideIcons.arrowRight`).
  final dynamic trailingIconData;

  /// Custom trailing widget (overrides [trailingIconData]).
  final Widget? trailingIcon;

  /// Icon size for leading and trailing icons (default: 16.0).
  final double? iconSize;

  /// Custom icon color (defaults to button foreground color).
  final Color? iconColor;

  /// Horizontal spacing between icon and text (default: 6.0).
  final double iconSpacing;

  /// Explicit width constraint for the button.
  final double? width;

  /// Explicit height constraint for the button.
  final double? height;

  /// Minimum width constraint.
  final double? minWidth;

  /// Maximum width constraint.
  final double? maxWidth;

  /// Whether the button should stretch to fill parent width (`width: double.infinity`).
  final bool isFullWidth;

  /// Text/content color of the button (defaults to `theme.colorScheme.primary`).
  final Color? foregroundColor;

  /// Content color when disabled or loading.
  final Color? disabledForegroundColor;

  /// Optional background color of the text button.
  final Color? backgroundColor;

  /// Hover overlay color (defaults to [Colors.transparent] to prevent background highlights on hover).
  final Color? hoverColor;

  /// Splash / pressed overlay color.
  final Color? splashColor;

  /// Focus overlay color.
  final Color? focusColor;

  /// Raw overlay color property override.
  final WidgetStateProperty<Color?>? overlayColor;

  /// Interactive ink feature factory (e.g. [NoSplash.splashFactory]).
  final InteractiveInkFeatureFactory? splashFactory;

  /// Corner border radius (defaults to `BorderRadius.circular(AppRadius.input)`).
  final BorderRadius? borderRadius;

  /// Border outline specification.
  final BorderSide? borderSide;

  /// Border outline color when [borderSide] is not explicitly supplied.
  final Color? borderColor;

  /// Border outline width when [borderSide] is not explicitly supplied.
  final double? borderWidth;

  /// Custom button shape override (overrides [borderRadius] and [borderSide]).
  final OutlinedBorder? shape;

  /// Internal padding for the button content (defaults to [EdgeInsets.zero] for seamless inline links).
  final EdgeInsetsGeometry? padding;

  /// Minimum button size (defaults to [Size.zero]).
  final Size? minimumSize;

  /// Maximum button size constraint.
  final Size? maximumSize;

  /// Material tap target size (defaults to [MaterialTapTargetSize.shrinkWrap]).
  final MaterialTapTargetSize? materialTapTargetSize;

  /// Visual density of the button (defaults to [VisualDensity.compact]).
  final VisualDensity? visualDensity;

  /// Text style for [text].
  final TextStyle? textStyle;

  /// Font size shorthand for [text] (default: 13.0 scaled via [AppScale.font]).
  final double? fontSize;

  /// Font weight shorthand for [text] (default: [FontWeight.w500]).
  final FontWeight? fontWeight;

  /// Text alignment for [text].
  final TextAlign? textAlign;

  /// Convenient flag to apply underline text decoration (e.g. for link styling).
  final bool underline;

  /// Text decoration override (e.g. [TextDecoration.underline]).
  final TextDecoration? decoration;

  /// Text decoration line color.
  final Color? decorationColor;

  /// Text decoration line style.
  final TextDecorationStyle? decorationStyle;

  /// Content alignment within the button (default: [Alignment.center]).
  final AlignmentGeometry alignment;

  /// Whether the button is interactable (default: true).
  final bool enabled;

  /// Whether the button should focus automatically on render.
  final bool autofocus;

  /// Focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Clip behavior of the button container (default: [Clip.antiAlias]).
  final Clip clipBehavior;

  /// Optional tooltip message shown on hover or long-press.
  final String? tooltip;

  /// Raw [ButtonStyle] override merged on top of computed styling.
  final ButtonStyle? style;

  Widget? _resolveIcon({
    Widget? customWidget,
    dynamic iconData,
    double? size,
    Color? color,
  }) {
    if (customWidget != null) return customWidget;
    if (iconData == null) return null;

    if (iconData is FaIconData) {
      return FaIcon(iconData, size: size ?? 16, color: color);
    } else if (iconData is IconData) {
      return Icon(iconData, size: size ?? 16, color: color);
    } else if (iconData is Widget) {
      return iconData;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isInteractive = enabled && !isLoading && onPressed != null;

    final effectiveForegroundColor =
        foregroundColor ?? theme.colorScheme.primary;

    final effectiveDisabledForegroundColor =
        disabledForegroundColor ??
        effectiveForegroundColor.withValues(alpha: 0.5);

    final currentContentColor = isInteractive
        ? effectiveForegroundColor
        : effectiveDisabledForegroundColor;

    final effectiveDecoration =
        decoration ??
        (underline ? TextDecoration.underline : TextDecoration.none);

    final effectiveTextStyle =
        (textStyle ??
                AppTypography.r13.copyWith(
                  fontSize: AppScale.font(fontSize ?? 13),
                  fontWeight: fontWeight ?? FontWeight.w500,
                  color: currentContentColor,
                  decoration: effectiveDecoration,
                  decorationColor: decorationColor ?? currentContentColor,
                  decorationStyle: decorationStyle,
                ))
            .copyWith(
              fontSize: fontSize != null ? AppScale.font(fontSize!) : null,
              fontWeight: fontWeight,
              color: textStyle?.color ?? currentContentColor,
              decoration: effectiveDecoration,
              decorationColor:
                  decorationColor ?? (textStyle?.color ?? currentContentColor),
              decorationStyle: decorationStyle,
            );

    final effectiveIconColor = iconColor ?? currentContentColor;

    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);

    OutlinedBorder? effectiveShape = shape;
    if (effectiveShape == null &&
        (borderRadius != null || borderSide != null || borderColor != null)) {
      BorderSide side = BorderSide.none;
      if (borderSide != null) {
        side = borderSide!;
      } else if (borderColor != null) {
        side = BorderSide(color: borderColor!, width: borderWidth ?? 1.0);
      }
      effectiveShape = RoundedRectangleBorder(
        borderRadius: effectiveBorderRadius,
        side: side,
      );
    }

    final baseStyle = TextButton.styleFrom(
      foregroundColor: effectiveForegroundColor,
      disabledForegroundColor: effectiveDisabledForegroundColor,
      backgroundColor: backgroundColor,
      padding: padding,
      minimumSize: minimumSize,
      maximumSize: maximumSize,
      tapTargetSize: materialTapTargetSize,
      visualDensity: visualDensity,
      shape: effectiveShape,
      alignment: alignment,
      splashFactory: splashFactory,
    );

    ButtonStyle effectiveStyle = style != null
        ? baseStyle.merge(style)
        : baseStyle;

    final WidgetStateProperty<Color?> resolvedOverlayColor =
        overlayColor ??
        style?.overlayColor ??
        WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return splashColor;
          }
          if (states.contains(WidgetState.hovered)) {
            return hoverColor ?? Colors.transparent;
          }
          if (states.contains(WidgetState.focused)) {
            return focusColor ?? Colors.transparent;
          }
          return Colors.transparent;
        });

    effectiveStyle = effectiveStyle.copyWith(
      overlayColor: resolvedOverlayColor,
    );

    // Build button content
    Widget content;
    if (isLoading) {
      content =
          loadingWidget ??
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: loadingIndicatorSize,
                height: loadingIndicatorSize,
                child: CircularProgressIndicator(
                  strokeWidth: loadingIndicatorStrokeWidth,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    loadingIndicatorColor ?? effectiveForegroundColor,
                  ),
                ),
              ),
              if (loadingText != null) ...[
                SizedBox(width: iconSpacing),
                Text(loadingText!, style: effectiveTextStyle),
              ],
            ],
          );
    } else if (child != null) {
      content = child!;
    } else {
      final effectiveLeadingIcon = _resolveIcon(
        customWidget: icon,
        iconData: iconData,
        size: iconSize,
        color: effectiveIconColor,
      );

      final effectiveTrailingIcon = _resolveIcon(
        customWidget: trailingIcon,
        iconData: trailingIconData,
        size: iconSize,
        color: effectiveIconColor,
      );

      if (effectiveLeadingIcon != null || effectiveTrailingIcon != null) {
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (effectiveLeadingIcon != null) ...[
              effectiveLeadingIcon,
              SizedBox(width: iconSpacing),
            ],
            if (text != null)
              Text(text!, style: effectiveTextStyle, textAlign: textAlign),
            if (effectiveTrailingIcon != null) ...[
              SizedBox(width: iconSpacing),
              effectiveTrailingIcon,
            ],
          ],
        );
      } else if (text != null) {
        content = Text(text!, style: effectiveTextStyle, textAlign: textAlign);
      } else {
        content = const SizedBox.shrink();
      }
    }

    Widget button = TextButton(
      onPressed: isInteractive ? onPressed : null,
      onLongPress: isInteractive ? onLongPress : null,
      style: effectiveStyle,
      focusNode: focusNode,
      autofocus: autofocus,
      clipBehavior: clipBehavior,
      child: content,
    );

    final double? effectiveWidth = isFullWidth ? double.infinity : width;

    if (effectiveWidth != null || height != null) {
      button = SizedBox(width: effectiveWidth, height: height, child: button);
    }

    if (minWidth != null || maxWidth != null) {
      button = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minWidth ?? 0.0,
          maxWidth: maxWidth ?? double.infinity,
        ),
        child: button,
      );
    }

    if (tooltip != null && tooltip!.isNotEmpty) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}
