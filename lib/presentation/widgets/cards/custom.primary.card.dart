import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable primary card component for Subsyra.
///
/// Encapsulates the application's standard card container styling:
/// - Surface background color (`theme.colorScheme.surface`)
/// - Standard outline border (`theme.colorScheme.outline`)
/// - Consistent card border radius (`AppRadius.card`)
/// - 16px default padding (or custom EdgeInsets)
///
/// Can be used as a plain content card or with optional title and header action slots.
/// Also supports interactive click callbacks, hover effects, custom shadows, and borders.
class CustomPrimaryCard extends StatefulWidget {
  const CustomPrimaryCard({
    super.key,
    this.child,
    this.title,
    this.subtitle,
    this.titleStyle,
    this.subtitleStyle,
    this.headerLeading,
    this.headerTrailing,
    this.headerSpacing = 16.0,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius,
    this.border,
    this.boxShadow,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
    this.onTap,
    this.onHover,
    this.enableHoverEffect = false,
  });

  /// Main body content of the card.
  final Widget? child;

  /// Optional card section title.
  final String? title;

  /// Optional card section subtitle.
  final String? subtitle;

  /// Custom typography style for [title].
  final TextStyle? titleStyle;

  /// Custom typography style for [subtitle].
  final TextStyle? subtitleStyle;

  /// Optional widget displayed on the left of the header title.
  final Widget? headerLeading;

  /// Optional widget displayed on the right of the header (e.g. dropdown, action button).
  final Widget? headerTrailing;

  /// Spacing between the header and the [child] content (default: 16.0).
  final double headerSpacing;

  /// Internal padding of the card container (default: 16 all around).
  final EdgeInsetsGeometry padding;

  /// External margin surrounding the card.
  final EdgeInsetsGeometry? margin;

  /// Card fill background color (defaults to [ColorScheme.surface]).
  final Color? backgroundColor;

  /// Card border outline color (defaults to [ColorScheme.outline]).
  final Color? borderColor;

  /// Outline border width (default: 1.0).
  final double borderWidth;

  /// Corner radius of the card (defaults to [BorderRadius.circular(AppRadius.card)]).
  final BorderRadiusGeometry? borderRadius;

  /// Complete border override. If provided, overrides [borderColor] and [borderWidth].
  final BoxBorder? border;

  /// Optional list of drop shadows.
  final List<BoxShadow>? boxShadow;

  /// Explicit card width.
  final double? width;

  /// Explicit card height.
  final double? height;

  /// Clip behavior of the card container (default: [Clip.none]).
  final Clip clipBehavior;

  /// Optional tap handler making the card interactive.
  final VoidCallback? onTap;

  /// Callback when mouse hover state changes.
  final ValueChanged<bool>? onHover;

  /// Whether to show a subtle lift/shadow on hover when clickable (default: false).
  final bool enableHoverEffect;

  @override
  State<CustomPrimaryCard> createState() => _CustomPrimaryCardState();
}

class _CustomPrimaryCardState extends State<CustomPrimaryCard> {
  bool _isHovered = false;

  void _handleHover(bool hovered) {
    if (widget.onHover != null) {
      widget.onHover!(hovered);
    }
    if (widget.enableHoverEffect || widget.onTap != null) {
      setState(() {
        _isHovered = hovered;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final effectiveBg = widget.backgroundColor ?? theme.colorScheme.surface;
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(AppRadius.card);

    final effectiveBorder =
        widget.border ??
        Border.all(
          color: widget.borderColor ?? theme.colorScheme.outline,
          width: widget.borderWidth,
        );

    final hasHeader =
        widget.title != null ||
        widget.subtitle != null ||
        widget.headerLeading != null ||
        widget.headerTrailing != null;

    Widget content;
    if (hasHeader) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (widget.headerLeading != null) ...[
                      widget.headerLeading!,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.title != null)
                            Text(
                              widget.title!,
                              style:
                                  widget.titleStyle ??
                                  AppTypography.h3.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle!,
                              style:
                                  widget.subtitleStyle ??
                                  AppTypography.r13.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.headerTrailing != null) ...[
                const SizedBox(width: 12),
                widget.headerTrailing!,
              ],
            ],
          ),
          if (widget.child != null) ...[
            SizedBox(height: widget.headerSpacing),
            widget.child!,
          ],
        ],
      );
    } else {
      content = widget.child ?? const SizedBox.shrink();
    }

    Widget card = Container(
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      padding: widget.padding,
      clipBehavior: widget.clipBehavior,
      decoration: BoxDecoration(
        color: effectiveBg,
        border: effectiveBorder,
        borderRadius: effectiveBorderRadius,
        boxShadow:
            widget.boxShadow ??
            ((widget.enableHoverEffect && _isHovered)
                ? [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null),
      ),
      child: content,
    );

    if (widget.onTap != null) {
      card = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: card,
        ),
      );
    } else if (widget.onHover != null || widget.enableHoverEffect) {
      card = MouseRegion(
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: card,
      );
    }

    return card;
  }
}
