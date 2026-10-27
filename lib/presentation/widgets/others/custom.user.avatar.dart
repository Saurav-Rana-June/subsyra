import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable, and reusable user avatar component for Subsyra.
///
/// Features:
/// - Supports 4 distinct content modes seamlessly:
///   1. User initials (e.g. `'SC'`, `'JD'`, or single letter `'A'`).
///   2. Full name derivation (automatically extracts up to 2 initials if [name] is provided).
///   3. Image avatar via [imageUrl], [imagePath], or [imageProvider] with automatic fallback.
///   4. Custom Icon or Child widget override.
/// - Flexible geometric shapes:
///   - Rounded rectangle matching Subsyra's design tokens ([AppRadius.input] or custom [borderRadius]).
///   - Pure circular mode via [isCircle] or [shape].
/// - Comprehensive visual styling:
///   - [backgroundColor], [textColor], [border], [borderColor], [borderWidth], [boxShadow], [gradient].
/// - Integrated status indicator/badge (e.g. online presence, notification dot) via [showBadge],
///   [badgeColor], [badgeWidget], and [badgeAlignment].
/// - Tap interaction and tooltip support.
class CustomUserAvatar extends StatelessWidget {
  const CustomUserAvatar({
    super.key,
    this.initials,
    this.name,
    this.size = 44.0,
    this.width,
    this.height,
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.fontSize,
    this.fontWeight = FontWeight.w600,
    this.shape = BoxShape.rectangle,
    this.isCircle = false,
    this.borderRadius,
    this.border,
    this.borderColor,
    this.borderWidth,
    this.boxShadow,
    this.gradient,
    this.imageUrl,
    this.imagePath,
    this.imageProvider,
    this.imageFit = BoxFit.cover,
    this.icon,
    this.iconData,
    this.iconSize,
    this.iconColor,
    this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.tooltip,
    this.showBadge = false,
    this.badgeColor,
    this.badgeSize = 10.0,
    this.badgeBorderColor,
    this.badgeBorderWidth = 2.0,
    this.badgeAlignment = Alignment.bottomRight,
    this.badgeOffset,
    this.badgeWidget,
  });

  /// Preset for a circular user avatar.
  const CustomUserAvatar.circle({
    super.key,
    this.initials,
    this.name,
    this.size = 44.0,
    this.width,
    this.height,
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.fontSize,
    this.fontWeight = FontWeight.w600,
    this.border,
    this.borderColor,
    this.borderWidth,
    this.boxShadow,
    this.gradient,
    this.imageUrl,
    this.imagePath,
    this.imageProvider,
    this.imageFit = BoxFit.cover,
    this.icon,
    this.iconData,
    this.iconSize,
    this.iconColor,
    this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.tooltip,
    this.showBadge = false,
    this.badgeColor,
    this.badgeSize = 10.0,
    this.badgeBorderColor,
    this.badgeBorderWidth = 2.0,
    this.badgeAlignment = Alignment.bottomRight,
    this.badgeOffset,
    this.badgeWidget,
  })  : shape = BoxShape.circle,
        isCircle = true,
        borderRadius = null;

  /// Preset for a dark primary avatar (used in customer banners and assigned-to boxes).
  const CustomUserAvatar.dark({
    super.key,
    this.initials,
    this.name,
    this.size = 44.0,
    this.width,
    this.height,
    this.textStyle,
    this.fontSize,
    this.fontWeight = FontWeight.w600,
    this.shape = BoxShape.rectangle,
    this.isCircle = false,
    this.borderRadius,
    this.border,
    this.borderColor,
    this.borderWidth,
    this.boxShadow,
    this.gradient,
    this.imageUrl,
    this.imagePath,
    this.imageProvider,
    this.imageFit = BoxFit.cover,
    this.icon,
    this.iconData,
    this.iconSize,
    this.iconColor,
    this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.tooltip,
    this.showBadge = false,
    this.badgeColor,
    this.badgeSize = 10.0,
    this.badgeBorderColor,
    this.badgeBorderWidth = 2.0,
    this.badgeAlignment = Alignment.bottomRight,
    this.badgeOffset,
    this.badgeWidget,
  })  : backgroundColor = AppColors.primaryDark,
        textColor = Colors.white;

  /// Direct user initials string (e.g. `'SC'`, `'A'`).
  final String? initials;

  /// Optional full user name from which initials are extracted if [initials] is null.
  final String? name;

  /// Diameter/size of the avatar (defaults to 44.0). Overridden if [width] or [height] are set.
  final double size;

  /// Explicit width (overrides [size]).
  final double? width;

  /// Explicit height (overrides [size]).
  final double? height;

  /// Background surface color of the avatar container.
  /// Defaults to [AppColors.lightInputBackground].
  final Color? backgroundColor;

  /// Typography color for text initials. Defaults to [ColorScheme.onSurface].
  final Color? textColor;

  /// Typography style override for text initials.
  final TextStyle? textStyle;

  /// Font size for initials. Defaults to automatic responsive sizing based on avatar dimensions.
  final double? fontSize;

  /// Font weight for initials (defaults to [FontWeight.w600]).
  final FontWeight fontWeight;

  /// Shape of the avatar container: [BoxShape.rectangle] or [BoxShape.circle].
  final BoxShape shape;

  /// Whether to render the avatar as a circle. Convenience alias for [BoxShape.circle].
  final bool isCircle;

  /// Corner radius for rectangular avatars. Defaults to [BorderRadius.circular(AppRadius.input)].
  final BorderRadiusGeometry? borderRadius;

  /// Full outline border override.
  final BoxBorder? border;

  /// Border outline color.
  final Color? borderColor;

  /// Border outline width.
  final double? borderWidth;

  /// Drop shadow list applied to the avatar container.
  final List<BoxShadow>? boxShadow;

  /// Optional background gradient.
  final Gradient? gradient;

  /// Network image URL for photo avatars.
  final String? imageUrl;

  /// Local asset image path for photo avatars.
  final String? imagePath;

  /// Generic [ImageProvider] for photo avatars.
  final ImageProvider? imageProvider;

  /// Fit rule for the image (defaults to [BoxFit.cover]).
  final BoxFit imageFit;

  /// Custom icon widget override.
  final Widget? icon;

  /// Icon data rendered when no image or text is provided.
  final IconData? iconData;

  /// Sizing for the fallback icon.
  final double? iconSize;

  /// Color for the fallback icon.
  final Color? iconColor;

  /// Complete custom child widget override.
  final Widget? child;

  /// Internal padding.
  final EdgeInsetsGeometry? padding;

  /// External margin.
  final EdgeInsetsGeometry? margin;

  /// Optional tap handler making the avatar interactive.
  final VoidCallback? onTap;

  /// Tooltip text displayed on mouse hover.
  final String? tooltip;

  /// Whether to show a presence/status indicator badge on the avatar corner.
  final bool showBadge;

  /// Color of the presence badge (defaults to [AppColors.successText]).
  final Color? badgeColor;

  /// Diameter of the presence badge (default: 10.0).
  final double badgeSize;

  /// Border color of the badge (defaults to [ColorScheme.surface] or white).
  final Color? badgeBorderColor;

  /// Stroke width of the badge outline (default: 2.0).
  final double badgeBorderWidth;

  /// Alignment of the presence badge (defaults to [Alignment.bottomRight]).
  final Alignment badgeAlignment;

  /// Positional offset for fine-tuning the badge placement.
  final Offset? badgeOffset;

  /// Custom widget replacing the circular presence dot badge.
  final Widget? badgeWidget;

  /// Helper method to extract initials from a full name.
  String _extractInitials(String? text) {
    if (text == null || text.trim().isEmpty) return '?';
    final parts = text.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveWidth = width ?? size;
    final effectiveHeight = height ?? size;

    final effectiveShape = isCircle ? BoxShape.circle : shape;
    final effectiveRadius = effectiveShape == BoxShape.circle
        ? null
        : (borderRadius ?? BorderRadius.circular(AppRadius.input));

    final effectiveBg = backgroundColor ?? AppColors.lightInputBackground;
    final effectiveFg = textColor ?? theme.colorScheme.onSurface;

    final effectiveBorder = border ??
        (borderColor != null
            ? Border.all(
                color: borderColor!,
                width: borderWidth ?? 1.0,
              )
            : null);

    final resolvedInitials = initials ?? (name != null ? _extractInitials(name) : '');

    // Resolve ImageProvider
    ImageProvider? resolvedImage = imageProvider;
    if (resolvedImage == null && imageUrl != null && imageUrl!.isNotEmpty) {
      resolvedImage = NetworkImage(imageUrl!);
    } else if (resolvedImage == null && imagePath != null && imagePath!.isNotEmpty) {
      resolvedImage = AssetImage(imagePath!);
    }

    Widget content;
    if (child != null) {
      content = child!;
    } else if (resolvedImage != null) {
      content = const SizedBox.shrink();
    } else if (resolvedInitials.isNotEmpty) {
      final defaultFontSize = fontSize ??
          AppScale.font(
            (effectiveHeight * (resolvedInitials.length > 1 ? 0.36 : 0.42))
                .clamp(10.0, 24.0),
          );

      content = Text(
        resolvedInitials,
        style: textStyle ??
            AppTypography.r14.copyWith(
              fontSize: defaultFontSize,
              fontWeight: fontWeight,
              color: effectiveFg,
              height: 1.0,
            ),
      );
    } else if (icon != null) {
      content = icon!;
    } else if (iconData != null) {
      content = Icon(
        iconData,
        size: iconSize ?? (effectiveHeight * 0.45),
        color: iconColor ?? effectiveFg,
      );
    } else {
      content = Text(
        '?',
        style: textStyle ??
            AppTypography.r14.copyWith(
              fontSize: fontSize ?? AppScale.font(effectiveHeight * 0.4),
              fontWeight: fontWeight,
              color: effectiveFg,
            ),
      );
    }

    Widget avatar = Container(
      width: effectiveWidth,
      height: effectiveHeight,
      margin: margin,
      padding: padding,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: effectiveShape,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: boxShadow,
        gradient: gradient,
        image: resolvedImage != null
            ? DecorationImage(
                image: resolvedImage,
                fit: imageFit,
              )
            : null,
      ),
      child: content,
    );

    // Apply interactive tap if requested
    if (onTap != null) {
      avatar = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: avatar,
        ),
      );
    }

    // Wrap with tooltip if provided
    if (tooltip != null && tooltip!.isNotEmpty) {
      avatar = Tooltip(
        message: tooltip!,
        child: avatar,
      );
    }

    // Apply status badge overlay if enabled
    if (showBadge) {
      final effectiveBadgeColor = badgeColor ?? AppColors.successText;
      final effectiveBadgeBorder = badgeBorderColor ?? theme.colorScheme.surface;

      final badge = badgeWidget ??
          Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: effectiveBadgeColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: effectiveBadgeBorder,
                width: badgeBorderWidth,
              ),
            ),
          );

      avatar = SizedBox(
        width: effectiveWidth,
        height: effectiveHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: avatar),
            Positioned.fill(
              child: Align(
                alignment: badgeAlignment,
                child: Transform.translate(
                  offset: badgeOffset ?? const Offset(0, 0),
                  child: badge,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return avatar;
  }
}
