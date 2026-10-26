import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable, and reusable progress bar component.
///
/// Suitable for subscription billing cycle tracking, storage quota meters,
/// onboarding completion indicators, and numeric milestone progress.
///
/// Features:
/// - Support for progress [value] (0.0 to 1.0, automatically clamped)
/// - Configurable [height], [width], and [borderRadius]
/// - Custom [progressColor], [trackColor], and optional [progressGradient]
/// - Smooth animated transitions via [animated] and [animationDuration]
/// - Alignment support (left-to-right, right-to-left, etc.)
class CustomProgressBar extends StatelessWidget {
  const CustomProgressBar({
    super.key,
    required this.value,
    this.height = 10.0,
    this.width = double.infinity,
    this.progressColor,
    this.trackColor,
    this.progressGradient,
    this.trackGradient,
    this.borderRadius,
    this.border,
    this.alignment = Alignment.centerLeft,
    this.animated = true,
    this.animationDuration = const Duration(milliseconds: 350),
    this.animationCurve = Curves.easeInOutCubic,
    this.padding,
    this.margin,
  });

  /// The progress ratio, between 0.0 (empty) and 1.0 (full).
  final double value;

  /// Height of the progress bar track (default: 10.0).
  final double height;

  /// Total width of the progress bar (default: [double.infinity]).
  final double width;

  /// Color of the filled progress indicator. Defaults to [AppColors.accentOrange].
  final Color? progressColor;

  /// Background color of the progress bar track. Defaults to [AppColors.lightProgressTrack].
  final Color? trackColor;

  /// Optional gradient for the filled progress indicator.
  final Gradient? progressGradient;

  /// Optional gradient for the track background.
  final Gradient? trackGradient;

  /// Border radius for both the track and the progress indicator.
  /// Defaults to [BorderRadius.circular(6)].
  final BorderRadiusGeometry? borderRadius;

  /// Optional border surrounding the track.
  final BoxBorder? border;

  /// Alignment of progress within the track (default: [Alignment.centerLeft]).
  final Alignment alignment;

  /// Whether changes to [value] animate smoothly (default: true).
  final bool animated;

  /// Duration of the progress animation (default: 350ms).
  final Duration animationDuration;

  /// Curve of the progress animation (default: [Curves.easeInOutCubic]).
  final Curve animationCurve;

  /// Internal padding.
  final EdgeInsetsGeometry? padding;

  /// External margin around the progress bar.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveTrackColor = trackColor ??
        (isDark
            ? theme.colorScheme.surfaceContainerHighest
            : AppColors.lightProgressTrack);

    final effectiveProgressColor = progressColor ?? AppColors.accentOrange;

    final effectiveRadius = borderRadius ??
        BorderRadius.circular(
          height > 0 ? (height / 2).clamp(4.0, 6.0) : 6.0,
        );

    final clampedValue = value.clamp(0.0, 1.0);

    return Container(
      height: height,
      width: width,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveTrackColor,
        gradient: trackGradient,
        borderRadius: effectiveRadius,
        border: border,
      ),
      alignment: alignment,
      clipBehavior: Clip.antiAlias,
      child: animated
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: clampedValue),
              duration: animationDuration,
              curve: animationCurve,
              builder: (context, animValue, _) {
                return FractionallySizedBox(
                  widthFactor: animValue,
                  alignment: alignment,
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressGradient == null
                          ? effectiveProgressColor
                          : null,
                      gradient: progressGradient,
                      borderRadius: effectiveRadius,
                    ),
                  ),
                );
              },
            )
          : FractionallySizedBox(
              widthFactor: clampedValue,
              alignment: alignment,
              child: Container(
                decoration: BoxDecoration(
                  color: progressGradient == null
                      ? effectiveProgressColor
                      : null,
                  gradient: progressGradient,
                  borderRadius: effectiveRadius,
                ),
              ),
            ),
    );
  }
}
