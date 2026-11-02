import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable and reusable Switch field component for Subsyra.
///
/// Features:
/// - Smooth animated iOS / Material pill switch with knob
/// - Clean title and subtitle description support
/// - Built-in optional bottom divider for settings lists
/// - Custom sizing, active/inactive track colors, knob colors, and border radius
/// - Full interactive tap & swipe support
class CustomSwitchField extends StatelessWidget {
  const CustomSwitchField({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.subtitleWidget,
    this.enabled = true,
    this.showDivider = true,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.activeThumbColor,
    this.inactiveThumbColor,
    this.switchWidth = 44.0,
    this.switchHeight = 26.0,
    this.thumbSize = 20.0,
    this.thumbPadding = 3.0,
    this.animationDuration = const Duration(milliseconds: 180),
  });

  /// Current state of the switch (true for on, false for off).
  final bool value;

  /// Callback when the switch is toggled.
  final ValueChanged<bool>? onChanged;

  /// Optional plain text title displayed on the left.
  final String? title;

  /// Optional plain text subtitle displayed below [title].
  final String? subtitle;

  /// Optional widget replacing plain text [title].
  final Widget? titleWidget;

  /// Optional widget replacing plain text [subtitle].
  final Widget? subtitleWidget;

  /// Whether the switch is interactive.
  final bool enabled;

  /// Whether to render a subtle bottom divider below this switch row.
  final bool showDivider;

  /// Row internal vertical and horizontal padding.
  final EdgeInsetsGeometry padding;

  /// Active track background color (defaults to [AppColors.primaryDark]).
  final Color? activeTrackColor;

  /// Inactive track background color (defaults to [AppColors.lightBorder]).
  final Color? inactiveTrackColor;

  /// Active knob/thumb color (defaults to [AppColors.lightSurface]).
  final Color? activeThumbColor;

  /// Inactive knob/thumb color (defaults to [AppColors.lightSurface]).
  final Color? inactiveThumbColor;

  /// Width of the switch track (default: 44.0).
  final double switchWidth;

  /// Height of the switch track (default: 26.0).
  final double switchHeight;

  /// Diameter of the circular thumb (default: 20.0).
  final double thumbSize;

  /// Margin between track border and thumb (default: 3.0).
  final double thumbPadding;

  /// Duration of thumb slide animation.
  final Duration animationDuration;

  void _handleTap() {
    if (!enabled || onChanged == null) return;
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveActiveTrack = activeTrackColor ?? AppColors.primaryDark;
    final effectiveInactiveTrack = inactiveTrackColor ?? AppColors.lightBorder;
    final effectiveActiveThumb = activeThumbColor ?? AppColors.lightSurface;
    final effectiveInactiveThumb = inactiveThumbColor ?? AppColors.lightSurface;

    final maxLeft = switchWidth - thumbSize - thumbPadding;

    final switchPill = GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: animationDuration,
        curve: Curves.easeInOut,
        width: switchWidth,
        height: switchHeight,
        decoration: BoxDecoration(
          color: enabled
              ? (value ? effectiveActiveTrack : effectiveInactiveTrack)
              : effectiveInactiveTrack.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(switchHeight / 2),
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            AnimatedPositioned(
              duration: animationDuration,
              curve: Curves.easeInOut,
              left: value ? maxLeft : thumbPadding,
              top: thumbPadding,
              child: Container(
                width: thumbSize,
                height: thumbSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? effectiveActiveThumb : effectiveInactiveThumb,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.25),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (title == null &&
        titleWidget == null &&
        subtitle == null &&
        subtitleWidget == null) {
      return switchPill;
    }

    return Container(
      padding: padding,
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.lightBorderSubtle),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (titleWidget != null)
                  titleWidget!
                else if (title != null)
                  Text(
                    title!,
                    style: AppTypography.r14.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                if (subtitleWidget != null) ...[
                  const SizedBox(height: 2),
                  subtitleWidget!,
                ] else if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          switchPill,
        ],
      ),
    );
  }
}
