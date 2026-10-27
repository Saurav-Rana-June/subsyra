import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing a single entry in a [CustomTimelineWidget].
class CustomTimelineItem {
  const CustomTimelineItem({
    this.title,
    this.description,
    this.timestamp,
    this.titleWidget,
    this.descriptionWidget,
    this.timestampWidget,
    this.content,
    this.trailing,
    this.dotColor,
    this.dotBorderColor,
    this.dotSize,
    this.dotBorderWidth,
    this.dotIcon,
    this.dotWidget,
    this.hasLine,
    this.onTap,
  });

  /// Primary event title string.
  final String? title;

  /// Secondary description / subtitle string.
  final String? description;

  /// Formatted date, time, or status timestamp string.
  final String? timestamp;

  /// Custom widget replacing the default [title] Text.
  final Widget? titleWidget;

  /// Custom widget replacing the default [description] Text.
  final Widget? descriptionWidget;

  /// Custom widget replacing the default [timestamp] Text.
  final Widget? timestampWidget;

  /// Complete custom body override replacing title, description, and timestamp.
  final Widget? content;

  /// Optional right-aligned trailing action, badge, or tag slot.
  final Widget? trailing;

  /// Solid fill color of the timeline indicator dot.
  final Color? dotColor;

  /// Outer ring / outline border color of the timeline dot.
  final Color? dotBorderColor;

  /// Explicit diameter of this item's indicator dot.
  final double? dotSize;

  /// Explicit border stroke width of this item's indicator dot.
  final double? dotBorderWidth;

  /// Optional icon rendered inside the indicator dot.
  final IconData? dotIcon;

  /// Custom widget replacing the circular indicator dot.
  final Widget? dotWidget;

  /// Explicit toggle for the connector line below this item.
  /// If null, [CustomTimelineWidget] automatically hides the line on the last item.
  final bool? hasLine;

  /// Tap callback for this timeline entry.
  final VoidCallback? onTap;
}

/// A modern, fully customizable, and reusable timeline component for Subsyra.
///
/// Designed for activity histories, subscription lifecycle events, audit trails,
/// order delivery steps, and changelogs.
///
/// Features:
/// - Supports both declarative data models via [items] and on-demand list rendering.
/// - Fully customizable indicator dots: size, color, outer ring, icons, or custom widgets.
/// - Configurable vertical connector lines: color, width, margins, or solid styling.
/// - Automatic line termination on the final entry unless explicitly overridden.
/// - Customizable typography tokens for title, description, and timestamp.
/// - Optional trailing action/badge slots and tap handling per entry.
/// - 100% theme driven: defaults to [Theme.of(context)] and [AppColors].
class CustomTimelineWidget extends StatelessWidget {
  const CustomTimelineWidget({
    super.key,
    required this.items,
    this.lineColor,
    this.lineWidth = 2.0,
    this.lineMargin = const EdgeInsets.symmetric(vertical: 4),
    this.defaultDotColor,
    this.defaultDotBorderColor,
    this.dotSize = 12.0,
    this.dotBorderWidth = 2.0,
    this.dotTopOffset = 4.0,
    this.horizontalSpacing = 14.0,
    this.itemSpacing = 20.0,
    this.titleSpacing = 2.0,
    this.descriptionSpacing = 2.0,
    this.titleStyle,
    this.descriptionStyle,
    this.timestampStyle,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.emptyWidget,
  });

  /// The list of timeline entries to render.
  final List<CustomTimelineItem> items;

  /// Color of the connecting lines between dots.
  /// Defaults to [ColorScheme.outline].
  final Color? lineColor;

  /// Stroke width of the vertical connecting lines (default: 2.0).
  final double lineWidth;

  /// Vertical margin around the connecting line segment.
  final EdgeInsetsGeometry lineMargin;

  /// Fallback fill color for dots if not specified on the individual item.
  /// Defaults to [AppColors.primaryDark].
  final Color? defaultDotColor;

  /// Fallback border/ring color for dots if not specified on the individual item.
  /// Defaults to [AppColors.lightBorder].
  final Color? defaultDotBorderColor;

  /// Diameter of the indicator dot (default: 12.0).
  final double dotSize;

  /// Outer border ring width of the indicator dot (default: 2.0).
  final double dotBorderWidth;

  /// Top offset spacing aligning the indicator dot with the first text line (default: 4.0).
  final double dotTopOffset;

  /// Spacing between the dot/line column and the text content (default: 14.0).
  final double horizontalSpacing;

  /// Bottom padding between consecutive timeline items (default: 20.0).
  final double itemSpacing;

  /// Spacing between title and description (default: 2.0).
  final double titleSpacing;

  /// Spacing between description and timestamp (default: 2.0).
  final double descriptionSpacing;

  /// Typography style for item titles.
  final TextStyle? titleStyle;

  /// Typography style for item descriptions.
  final TextStyle? descriptionStyle;

  /// Typography style for item timestamps.
  final TextStyle? timestampStyle;

  /// Outer padding surrounding the timeline list.
  final EdgeInsetsGeometry padding;

  /// Whether the scroll view should wrap its contents.
  final bool shrinkWrap;

  /// Scroll physics if placed inside a scrollable container.
  final ScrollPhysics physics;

  /// Widget rendered when [items] is empty.
  final Widget? emptyWidget;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return emptyWidget ?? const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final effectiveLineColor = lineColor ?? theme.colorScheme.outline;
    final effectiveDotColor = defaultDotColor ?? AppColors.primaryDark;
    final effectiveRingColor = defaultDotBorderColor ?? AppColors.lightBorder;

    return ListView.builder(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isLast = index == items.length - 1;
        final hasLine = item.hasLine ?? (!isLast);

        final currentDotSize = item.dotSize ?? dotSize;
        final currentDotBorderWidth = item.dotBorderWidth ?? dotBorderWidth;
        final currentDotColor = item.dotColor ?? effectiveDotColor;
        final currentRingColor = item.dotBorderColor ?? effectiveRingColor;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Indicator Dot & Vertical Connector Line Column
              SizedBox(
                width: currentDotSize + (currentDotBorderWidth * 2).clamp(0, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: dotTopOffset),
                    // Indicator Dot
                    item.dotWidget ??
                        Container(
                          width: currentDotSize,
                          height: currentDotSize,
                          decoration: BoxDecoration(
                            color: currentDotColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: currentRingColor,
                              width: currentDotBorderWidth,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: item.dotIcon != null
                              ? Icon(
                                  item.dotIcon,
                                  size: currentDotSize * 0.6,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                    // Connecting Line
                    if (hasLine)
                      Expanded(
                        child: Container(
                          width: lineWidth,
                          margin: lineMargin,
                          color: effectiveLineColor,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: horizontalSpacing),

              // Content Body
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : itemSpacing),
                  child: item.content ??
                      _buildDefaultContent(
                        context,
                        item,
                        theme: theme,
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDefaultContent(
    BuildContext context,
    CustomTimelineItem item, {
    required ThemeData theme,
  }) {
    Widget contentBody = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.titleWidget != null)
          item.titleWidget!
        else if (item.title != null)
          Text(
            item.title!,
            style: titleStyle ??
                AppTypography.r13.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
          ),
        if (item.descriptionWidget != null) ...[
          SizedBox(height: titleSpacing),
          item.descriptionWidget!,
        ] else if (item.description != null) ...[
          SizedBox(height: titleSpacing),
          Text(
            item.description!,
            style: descriptionStyle ??
                AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                  height: 1.4,
                ),
          ),
        ],
        if (item.timestampWidget != null) ...[
          SizedBox(height: descriptionSpacing),
          item.timestampWidget!,
        ] else if (item.timestamp != null) ...[
          SizedBox(height: descriptionSpacing),
          Text(
            item.timestamp!,
            style: timestampStyle ??
                AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
          ),
        ],
      ],
    );

    if (item.trailing != null) {
      contentBody = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: contentBody),
          const SizedBox(width: 12),
          item.trailing!,
        ],
      );
    }

    if (item.onTap != null) {
      contentBody = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: item.onTap,
          behavior: HitTestBehavior.opaque,
          child: contentBody,
        ),
      );
    }

    return contentBody;
  }
}
