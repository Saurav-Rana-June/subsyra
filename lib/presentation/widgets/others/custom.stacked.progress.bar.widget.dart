import 'package:flutter/material.dart';

/// Data class representing a single colored slice in a [CustomStackedProgressBarWidget].
class StackedProgressItem {
  const StackedProgressItem({
    required this.value,
    required this.color,
    this.tooltip,
  }) : assert(value >= 0, 'StackedProgressItem value must be non-negative');

  /// The numeric value / weight for this slice (can be raw counts or percentages).
  final double value;

  /// The fill color of this slice.
  final Color color;

  /// Optional tooltip message shown on hover.
  final String? tooltip;
}

/// A modern, reusable multi-segment horizontal progress bar widget.
///
/// Divides a horizontal track into multiple proportional colored segments.
/// Ideal for tier mix visualizations, churn breakdown, multi-status distributions,
/// and composition breakdowns.
class CustomStackedProgressBarWidget extends StatelessWidget {
  const CustomStackedProgressBarWidget({
    super.key,
    required this.items,
    this.height = 14.0,
    this.width = double.infinity,
    this.borderRadius,
    this.backgroundColor,
    this.margin,
    this.padding,
  });

  /// The list of progress segments to render.
  final List<StackedProgressItem> items;

  /// Height of the stacked progress bar track (default: 14.0).
  final double height;

  /// Total width of the progress bar (default: [double.infinity]).
  final double width;

  /// Border radius of the outer track container.
  /// Defaults to `BorderRadius.circular(7)`.
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color for the empty or unfilled track.
  final Color? backgroundColor;

  /// External margin around the widget.
  final EdgeInsetsGeometry? margin;

  /// Internal padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(7.0);

    // Filter out items with non-positive values to prevent zero/negative flex errors
    final validItems = items.where((i) => i.value > 0).toList();

    // Calculate sum of values
    final total = validItems.fold<double>(0.0, (acc, item) => acc + item.value);

    Widget barContent;
    if (total <= 0 || validItems.isEmpty) {
      barContent = Container(color: backgroundColor ?? Colors.transparent);
    } else {
      barContent = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: validItems.map((item) {
          // Normalize flex to an integer proportion out of 10,000 for precision
          final flex = ((item.value / total) * 10000).round();
          if (flex <= 0) return const SizedBox.shrink();

          Widget slice = Container(color: item.color);
          if (item.tooltip != null && item.tooltip!.isNotEmpty) {
            slice = Tooltip(message: item.tooltip!, child: slice);
          }

          return Expanded(flex: flex, child: slice);
        }).toList(),
      );
    }

    Widget result = ClipRRect(
      borderRadius: effectiveBorderRadius,
      child: Container(
        width: width,
        height: height,
        color: backgroundColor,
        child: barContent,
      ),
    );

    if (padding != null) {
      result = Padding(padding: padding!, child: result);
    }
    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }

    return result;
  }
}
