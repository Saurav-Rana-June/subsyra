import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable and reusable outlined button component for Subsyra.
///
/// Features:
/// - Supports 3 distinct display modes seamlessly:
///   1. With Icon and Label (e.g. `[Icon] View Invoices`)
///   2. Without Icon / Label only (e.g. `Keep Current Plan`)
///   3. Without Label / Icon only (e.g. `[Icon]` like 44x44 notification bell button)
/// - Clean stroke border with customizable [borderColor], [borderWidth], or [borderSide]
/// - Minimal, sleek hover effect without drop shadows
/// - Rounded container matching Subsyra's design tokens (`AppRadius.input`)
/// - Integrated reactive loading indicator with customizable spinner size and stroke
/// - FontAwesome, LucideIcons, or custom IconData/Widget support for leading and trailing icons
/// - Flexible dimensions: full-width (`isFullWidth`), explicit `width`/`height`, or intrinsic sizing
/// - Responsive typography scaling via [AppScale.font] and [AppTypography.r13]
/// - Built-in tooltip support for compact icon-only states.
class CustomOutlinedButton extends StatelessWidget {
  const CustomOutlinedButton({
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
    this.iconSpacing = 8.0,
    this.width,
    this.height = 44.0,
    this.minWidth,
    this.maxWidth,
    this.isFullWidth = false,
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.borderSide,
    this.borderColor,
    this.borderWidth = 1.0,
    this.shape,
    this.borderRadius,
    this.hoverColor,
    this.splashColor,
    this.overlayColor,
    this.elevation = 0.0,
    this.hoverElevation,
    this.pressedElevation,
    this.padding,
    this.textStyle,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.alignment = Alignment.center,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.clipBehavior = Clip.antiAlias,
    this.tooltip,
    this.style,
  });

  /// Button label text. When null, renders in icon-only mode if an icon is provided.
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

  /// Convenient IconData, FaIconData, or Widget for leading icon (e.g. `LucideIcons.bell`, `LucideIcons.filter`).
  final dynamic iconData;

  /// Custom leading widget (overrides [iconData]).
  final Widget? icon;

  /// Convenient IconData, FaIconData, or Widget for trailing icon.
  final dynamic trailingIconData;

  /// Custom trailing widget (overrides [trailingIconData]).
  final Widget? trailingIcon;

  /// Icon size for leading and trailing icons (default: 16.0).
  final double? iconSize;

  /// Custom icon color (defaults to button foreground color).
  final Color? iconColor;

  /// Horizontal spacing between icon and text (default: 8.0).
  final double iconSpacing;

  /// Explicit width constraint for the button. Defaults to square ([height]) in icon-only mode.
  final double? width;

  /// Explicit height constraint for the button (default: 44.0).
  final double? height;

  /// Minimum width constraint.
  final double? minWidth;

  /// Maximum width constraint.
  final double? maxWidth;

  /// Whether the button should stretch to fill parent width (`width: double.infinity`).
  final bool isFullWidth;

  /// Background surface color (defaults to `theme.colorScheme.surface`).
  final Color? backgroundColor;

  /// Text and icon content color (defaults to `theme.colorScheme.onSurface`).
  final Color? foregroundColor;

  /// Background color when disabled or loading.
  final Color? disabledBackgroundColor;

  /// Content color when disabled or loading.
  final Color? disabledForegroundColor;

  /// Direct border specification. Overrides [borderColor] and [borderWidth].
  final BorderSide? borderSide;

  /// Border outline stroke color (defaults to `theme.colorScheme.outline`).
  final Color? borderColor;

  /// Border outline width (default: 1.0).
  final double? borderWidth;

  /// Custom button shape override (overrides [borderRadius] and [borderSide]).
  final OutlinedBorder? shape;

  /// Corner border radius (defaults to `BorderRadius.circular(AppRadius.input)`).
  final BorderRadius? borderRadius;

  /// Hover overlay color. Defaults to a minimal, subtle translucent tint.
  final Color? hoverColor;

  /// Splash / pressed overlay color.
  final Color? splashColor;

  /// Raw overlay color property override.
  final WidgetStateProperty<Color?>? overlayColor;

  /// Base elevation of the button (default: 0.0).
  final double elevation;

  /// Elevation when hovered (default: 0.0 to prevent drop shadows).
  final double? hoverElevation;

  /// Elevation when pressed.
  final double? pressedElevation;

  /// Internal padding for the button content. Defaults to zero in icon-only mode.
  final EdgeInsetsGeometry? padding;

  /// Text style for [text].
  final TextStyle? textStyle;

  /// Font size shorthand for [text] (default: 13.0 scaled via [AppScale.font]).
  final double? fontSize;

  /// Font weight shorthand for [text] (default: [FontWeight.w500]).
  final FontWeight? fontWeight;

  /// Text alignment for [text].
  final TextAlign? textAlign;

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
      return FaIcon(
        iconData,
        size: size ?? 16,
        color: color,
      );
    } else if (iconData is IconData) {
      return Icon(
        iconData,
        size: size ?? 16,
        color: color,
      );
    } else if (iconData is Widget) {
      return iconData;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isInteractive = enabled && !isLoading && onPressed != null;

    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.surface;
    final effectiveForegroundColor =
        foregroundColor ?? theme.colorScheme.onSurface;

    final effectiveDisabledBackgroundColor = disabledBackgroundColor ??
        effectiveBackgroundColor.withValues(alpha: 0.5);
    final effectiveDisabledForegroundColor = disabledForegroundColor ??
        effectiveForegroundColor.withValues(alpha: 0.5);

    final currentContentColor = isInteractive
        ? effectiveForegroundColor
        : effectiveDisabledForegroundColor;

    final effectiveTextStyle = (textStyle ??
            AppTypography.r13.copyWith(
              fontSize: AppScale.font(fontSize ?? 13),
              fontWeight: fontWeight ?? FontWeight.w500,
              color: currentContentColor,
            ))
        .copyWith(
          fontSize: fontSize != null ? AppScale.font(fontSize!) : null,
          fontWeight: fontWeight,
          color: textStyle?.color ?? currentContentColor,
        );

    final effectiveIconColor = iconColor ?? currentContentColor;

    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);

    final BorderSide effectiveBorderSide = borderSide ??
        BorderSide(
          color: borderColor ?? theme.colorScheme.outline,
          width: borderWidth ?? 1.0,
        );

    final OutlinedBorder effectiveShape = shape ??
        RoundedRectangleBorder(
          borderRadius: effectiveBorderRadius,
          side: effectiveBorderSide,
        );

    final isIconOnly = (text == null || text!.isEmpty) && child == null;
    final EdgeInsetsGeometry effectivePadding = padding ??
        (isIconOnly
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 10));

    final effectiveElevation =
        WidgetStateProperty.resolveWith<double?>((states) {
      if (states.contains(WidgetState.pressed)) {
        return pressedElevation ?? elevation;
      }
      if (states.contains(WidgetState.hovered)) {
        return hoverElevation ?? 0.0;
      }
      return elevation;
    });

    final effectiveShadowColor =
        WidgetStateProperty.resolveWith<Color?>((states) {
      return Colors.transparent;
    });

    final Color minimalHoverColor = hoverColor ??
        (theme.brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04));

    final WidgetStateProperty<Color?> resolvedOverlayColor = overlayColor ??
        WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return splashColor ?? minimalHoverColor.withValues(alpha: 0.12);
          }
          if (states.contains(WidgetState.hovered)) {
            return minimalHoverColor;
          }
          return null;
        });

    final baseStyle = OutlinedButton.styleFrom(
      backgroundColor: effectiveBackgroundColor,
      foregroundColor: effectiveForegroundColor,
      disabledBackgroundColor: effectiveDisabledBackgroundColor,
      disabledForegroundColor: effectiveDisabledForegroundColor,
      elevation: 0.0,
      shadowColor: Colors.transparent,
      side: effectiveBorderSide,
      shape: effectiveShape,
      padding: effectivePadding,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      alignment: alignment,
    );

    ButtonStyle effectiveStyle =
        style != null ? baseStyle.merge(style) : baseStyle;

    effectiveStyle = effectiveStyle.copyWith(
      elevation: effectiveElevation,
      shadowColor: effectiveShadowColor,
      overlayColor: resolvedOverlayColor,
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return effectiveBorderSide.copyWith(
            color: effectiveBorderSide.color.withValues(alpha: 0.5),
          );
        }
        return effectiveBorderSide;
      }),
    );

    // Build button content
    Widget content;
    if (isLoading) {
      content = loadingWidget ??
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
                Text(
                  loadingText!,
                  style: effectiveTextStyle,
                ),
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

      final hasLeadingIcon = effectiveLeadingIcon != null;
      final hasTrailingIcon = effectiveTrailingIcon != null;
      final hasText = text != null && text!.isNotEmpty;

      if (hasText && (hasLeadingIcon || hasTrailingIcon)) {
        // Mode 1: With Icon and Label
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (effectiveLeadingIcon != null) ...[
              effectiveLeadingIcon,
              SizedBox(width: iconSpacing),
            ],
            Text(
              text!,
              style: effectiveTextStyle,
              textAlign: textAlign,
            ),
            if (effectiveTrailingIcon != null) ...[
              SizedBox(width: iconSpacing),
              effectiveTrailingIcon,
            ],
          ],
        );
      } else if (hasText) {
        // Mode 2: Without Icon / Label only
        content = Text(
          text!,
          style: effectiveTextStyle,
          textAlign: textAlign,
        );
      } else if (hasLeadingIcon || hasTrailingIcon) {
        // Mode 3: Without Label / Icon only
        content = Center(
          child: effectiveLeadingIcon ?? effectiveTrailingIcon!,
        );
      } else {
        content = const SizedBox.shrink();
      }
    }

    Widget button = OutlinedButton(
      onPressed: isInteractive ? onPressed : null,
      onLongPress: isInteractive ? onLongPress : null,
      style: effectiveStyle,
      focusNode: focusNode,
      autofocus: autofocus,
      clipBehavior: clipBehavior,
      child: content,
    );

    final double? effectiveWidth = isFullWidth
        ? double.infinity
        : (width ?? (isIconOnly ? height : null));

    if (effectiveWidth != null || height != null) {
      button = SizedBox(
        width: effectiveWidth,
        height: height,
        child: button,
      );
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
      button = Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}
