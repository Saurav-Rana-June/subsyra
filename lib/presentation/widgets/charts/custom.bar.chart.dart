import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing an individual bar item in [CustomBarChart].
class CustomBarChartItem {
  /// Ratio/factor of the bar height, between 0.0 and 1.0.
  final double heightFactor;

  /// Category or axis label displayed below the bar (e.g. 'Active', 'Q1').
  final String label;

  /// Metric or percentage string displayed above the category label (e.g. '72%', '$45K').
  final String? valueLabel;

  /// Custom bar fill color override for this specific column.
  final Color? barColor;

  /// Custom track background color override for this specific column.
  final Color? trackColor;

  /// Optional gradient for this bar's fill.
  final Gradient? barGradient;

  /// Optional tooltip message shown on hover or long-press.
  final String? tooltip;

  const CustomBarChartItem({
    required this.heightFactor,
    required this.label,
    this.valueLabel,
    this.barColor,
    this.trackColor,
    this.barGradient,
    this.tooltip,
  });
}

/// A modern, responsive, and fully customizable bar chart component.
///
/// Features:
/// - Clean vertical bar columns with background track containers
/// - Configurable Y-axis scale labels and dimension
/// - Category labels and metric percentage callouts
/// - Smooth entrance height animation
/// - Per-bar color/gradient customization and interactive tooltips / tap callbacks
class CustomBarChart extends StatelessWidget {
  const CustomBarChart({
    super.key,
    required this.items,
    this.yAxisLabels = const ['100', '80', '60', '40', '20', '0'],
    this.showYAxis = true,
    this.chartHeight = 288.0,
    this.yAxisWidth = 28.0,
    this.spacing = 12.0,
    this.barPadding = const EdgeInsets.symmetric(horizontal: 5),
    this.barBorderRadius,
    this.barColor,
    this.trackColor,
    this.barGradient,
    this.labelSpacing = 12.0,
    this.yAxisTextStyle,
    this.labelTextStyle,
    this.valueTextStyle,
    this.showValueLabels = true,
    this.showCategoryLabels = true,
    this.animated = true,
    this.animationDuration = const Duration(milliseconds: 600),
    this.animationCurve = Curves.easeOutCubic,
    this.onBarTap,
  });

  /// The list of bar data models to render.
  final List<CustomBarChartItem> items;

  /// Y-axis tick mark labels from top (highest) to bottom (lowest).
  final List<String> yAxisLabels;

  /// Whether to render the Y-axis label column on the left (default: true).
  final bool showYAxis;

  /// Total height of the bar chart area (default: 288.0).
  final double chartHeight;

  /// Width reserved for the Y-axis text labels (default: 28.0).
  final double yAxisWidth;

  /// Horizontal spacing between Y-axis labels and the bar columns (default: 12.0).
  final double spacing;

  /// Horizontal padding around each individual bar column (default: 5.0 horizontal).
  final EdgeInsetsGeometry barPadding;

  /// Border radius of the bar track and indicator (defaults to [AppRadius.input]).
  final BorderRadiusGeometry? barBorderRadius;

  /// Default bar fill color (defaults to [ColorScheme.secondary]).
  final Color? barColor;

  /// Default track background color (defaults to [AppColors.lightProgressTrack]).
  final Color? trackColor;

  /// Default gradient applied to all bars.
  final Gradient? barGradient;

  /// Vertical spacing between the bottom of the bars and the labels (default: 12.0).
  final double labelSpacing;

  /// Text style for Y-axis numbers.
  final TextStyle? yAxisTextStyle;

  /// Text style for bottom category labels (e.g. 'Active').
  final TextStyle? labelTextStyle;

  /// Text style for metric values (e.g. '72%').
  final TextStyle? valueTextStyle;

  /// Whether to show the metric/percentage label above the category label (default: true).
  final bool showValueLabels;

  /// Whether to show the bottom category label (default: true).
  final bool showCategoryLabels;

  /// Whether bars animate on load/update (default: true).
  final bool animated;

  /// Duration of the bar growth animation (default: 600ms).
  final Duration animationDuration;

  /// Curve of the bar growth animation (default: [Curves.easeOutCubic]).
  final Curve animationCurve;

  /// Optional callback invoked when a bar column is tapped.
  final void Function(int index, CustomBarChartItem item)? onBarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showYAxis && yAxisLabels.isNotEmpty) ...[
          _buildYAxis(context),
          SizedBox(width: spacing),
        ],
        Expanded(child: _buildBarsAndLabels(context)),
      ],
    );
  }

  Widget _buildYAxis(BuildContext context) {
    final effectiveStyle = yAxisTextStyle ??
        AppTypography.r12.copyWith(
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondaryLight,
        );

    return SizedBox(
      height: chartHeight,
      width: yAxisWidth,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: yAxisLabels
            .map(
              (label) => Text(
                label,
                style: effectiveStyle,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildBarsAndLabels(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBarColumns(context),
        if (showValueLabels || showCategoryLabels) ...[
          SizedBox(height: labelSpacing),
          _buildBarLabels(context),
        ],
      ],
    );
  }

  Widget _buildBarColumns(BuildContext context) {
    return SizedBox(
      height: chartHeight,
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Expanded(
            child: _buildSingleBarTrack(context, index, item),
          );
        }),
      ),
    );
  }

  Widget _buildSingleBarTrack(
    BuildContext context,
    int index,
    CustomBarChartItem item,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveTrackBg = item.trackColor ??
        trackColor ??
        (isDark
            ? theme.colorScheme.surfaceContainerHighest
            : AppColors.lightProgressTrack);

    final effectiveBarColor = item.barColor ??
        barColor ??
        theme.colorScheme.secondary;

    final effectiveRadius = barBorderRadius ??
        BorderRadius.circular(AppRadius.input);

    final clampedFactor = item.heightFactor.clamp(0.0, 1.0);

    Widget barContent = Container(
      decoration: BoxDecoration(
        color: effectiveTrackBg,
        borderRadius: effectiveRadius,
      ),
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.antiAlias,
      child: animated
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: clampedFactor),
              duration: animationDuration,
              curve: animationCurve,
              builder: (context, animFactor, _) {
                return FractionallySizedBox(
                  heightFactor: animFactor,
                  widthFactor: 1.0,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    decoration: BoxDecoration(
                      color: (item.barGradient ?? barGradient) == null
                          ? effectiveBarColor
                          : null,
                      gradient: item.barGradient ?? barGradient,
                      borderRadius: effectiveRadius,
                    ),
                  ),
                );
              },
            )
          : FractionallySizedBox(
              heightFactor: clampedFactor,
              widthFactor: 1.0,
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  color: (item.barGradient ?? barGradient) == null
                      ? effectiveBarColor
                      : null,
                  gradient: item.barGradient ?? barGradient,
                  borderRadius: effectiveRadius,
                ),
              ),
            ),
    );

    if (item.tooltip != null && item.tooltip!.isNotEmpty) {
      barContent = Tooltip(
        message: item.tooltip!,
        child: barContent,
      );
    }

    if (onBarTap != null) {
      barContent = InkWell(
        onTap: () => onBarTap!(index, item),
        borderRadius: effectiveRadius is BorderRadius
            ? effectiveRadius
            : BorderRadius.circular(AppRadius.input),
        child: barContent,
      );
    }

    return Padding(
      padding: barPadding,
      child: barContent,
    );
  }

  Widget _buildBarLabels(BuildContext context) {
    final theme = Theme.of(context);

    final effectiveValueStyle = valueTextStyle ??
        AppTypography.r13.copyWith(
          color: theme.colorScheme.onSurface,
        );

    final effectiveCategoryStyle = labelTextStyle ??
        AppTypography.r12.copyWith(
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondaryLight,
        );

    return Row(
      children: items.map((item) {
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showValueLabels && item.valueLabel != null)
                Text(
                  item.valueLabel!,
                  style: effectiveValueStyle,
                ),
              if (showCategoryLabels)
                Text(
                  item.label,
                  style: effectiveCategoryStyle,
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
