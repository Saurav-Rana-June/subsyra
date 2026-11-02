import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing a single segment tab in [CustomSegmentTab].
class CustomSegmentTabItem<T> {
  const CustomSegmentTabItem({
    required this.value,
    this.label,
    this.labelWidget,
    this.leading,
    this.iconData,
    this.trailing,
    this.badge,
    this.customWidget,
    this.enabled = true,
    this.tooltip,
    this.padding,
    this.width,
    this.flex = 1,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.selectedTextStyle,
    this.unselectedTextStyle,
    this.borderRadius,
    this.selectedBorder,
    this.unselectedBorder,
    this.selectedShadow,
  });

  /// The unique underlying value represented by this segment tab.
  final T value;

  /// Plain text label for the tab.
  final String? label;

  /// Custom widget replacing the plain text [label].
  final Widget? labelWidget;

  /// Leading widget (e.g. icon, indicator dot, avatar).
  final Widget? leading;

  /// Convenient leading icon (supports [IconData], [FaIconData], or [Widget]).
  final dynamic iconData;

  /// Trailing widget (e.g. custom badge, tag, indicator, counter).
  final Widget? trailing;

  /// Convenience alias for trailing badge (rendered if [trailing] is null).
  final Widget? badge;

  /// Complete custom widget override replacing the default tab content layout.
  /// Selection styling, ink reaction, and borders will still wrap this widget.
  final Widget? customWidget;

  /// Whether this segment is interactive.
  final bool enabled;

  /// Optional tooltip message shown on hover.
  final String? tooltip;

  /// Custom padding override for this specific segment tab.
  final EdgeInsetsGeometry? padding;

  /// Explicit width override for this specific segment tab.
  final double? width;

  /// Flex value when parent [CustomSegmentTab.isExpanded] is true. Defaults to 1.
  final int flex;

  /// Active background color override for this item.
  final Color? selectedBackgroundColor;

  /// Inactive background color override for this item.
  final Color? unselectedBackgroundColor;

  /// Active text/icon color override for this item.
  final Color? selectedForegroundColor;

  /// Inactive text/icon color override for this item.
  final Color? unselectedForegroundColor;

  /// Active text style override for this item.
  final TextStyle? selectedTextStyle;

  /// Inactive text style override for this item.
  final TextStyle? unselectedTextStyle;

  /// Border radius override for this item.
  final BorderRadius? borderRadius;

  /// Active border override for this item.
  final BoxBorder? selectedBorder;

  /// Inactive border override for this item.
  final BoxBorder? unselectedBorder;

  /// Active drop shadow override for this item.
  final List<BoxShadow>? selectedShadow;
}

/// A modern, responsive, and completely customizable segmented tab/pill control.
///
/// Designed to support:
/// - Cadence switchers (Monthly vs. Yearly with savings badges).
/// - Multi-state mode selectors (Grid vs. List, Light vs. Dark, All vs. Filtered).
/// - Equal-width tabs (`isExpanded: true`) or intrinsic content tabs.
/// - Full design-token adherence without hardcoded colors or fonts.
/// - Fluid animated transitions between active and inactive states.
/// - Custom item builders, leading/trailing widgets, badges, tooltips, and icons.
class CustomSegmentTab<T> extends StatelessWidget {
  const CustomSegmentTab({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onTabSelected,
    this.height = 44.0,
    this.width,
    this.itemWidth,
    this.isExpanded = false,
    this.isScrollable = false,
    this.scrollPhysics,
    this.scrollController,
    this.tabSpacing = 4.0,
    this.padding = const EdgeInsets.all(4.0),
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 20.0),
    this.itemAlignment = Alignment.center,
    this.mainAxisSize = MainAxisSize.min,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.shadows,
    this.decoration,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.selectedTextStyle,
    this.unselectedTextStyle,
    this.tabBorderRadius,
    this.selectedBorder,
    this.unselectedBorder,
    this.selectedShadow,
    this.unselectedShadow,
    this.iconSpacing = 8.0,
    this.trailingSpacing = 10.0,
    this.iconSize = 16.0,
    this.animateTransitions = true,
    this.animationDuration = const Duration(milliseconds: 200),
    this.animationCurve = Curves.easeInOut,
    this.hoverColor,
    this.splashColor,
    this.disabledOpacity = 0.45,
    this.itemBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
  });

  /// Factory constructor for quickly constructing a segment tab from a list of strings.
  factory CustomSegmentTab.fromStrings({
    Key? key,
    required List<String> tabs,
    required String selectedTab,
    required ValueChanged<String> onTabSelected,
    Widget? Function(String tab)? trailingBuilder,
    Widget? Function(String tab)? leadingBuilder,
    dynamic Function(String tab)? iconBuilder,
    bool Function(String tab)? enabledBuilder,
    String? Function(String tab)? tooltipBuilder,
    EdgeInsetsGeometry? Function(String tab)? paddingBuilder,
    double? height = 44.0,
    double? width,
    double? itemWidth,
    bool isExpanded = false,
    bool isScrollable = false,
    ScrollPhysics? scrollPhysics,
    ScrollController? scrollController,
    double tabSpacing = 4.0,
    EdgeInsetsGeometry padding = const EdgeInsets.all(4.0),
    EdgeInsetsGeometry itemPadding = const EdgeInsets.symmetric(
      horizontal: 20.0,
    ),
    Alignment itemAlignment = Alignment.center,
    MainAxisSize mainAxisSize = MainAxisSize.min,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    BoxBorder? border,
    List<BoxShadow>? shadows,
    Decoration? decoration,
    Color? selectedBackgroundColor,
    Color? unselectedBackgroundColor,
    Color? selectedForegroundColor,
    Color? unselectedForegroundColor,
    TextStyle? selectedTextStyle,
    TextStyle? unselectedTextStyle,
    BorderRadius? tabBorderRadius,
    BoxBorder? selectedBorder,
    BoxBorder? unselectedBorder,
    List<BoxShadow>? selectedShadow,
    List<BoxShadow>? unselectedShadow,
    double iconSpacing = 8.0,
    double trailingSpacing = 10.0,
    double iconSize = 16.0,
    bool animateTransitions = true,
    Duration animationDuration = const Duration(milliseconds: 200),
    Curve animationCurve = Curves.easeInOut,
    Color? hoverColor,
    Color? splashColor,
    double disabledOpacity = 0.45,
    Widget Function(
      BuildContext context,
      CustomSegmentTabItem<String> item,
      bool isSelected,
    )?
    itemBuilder,
  }) {
    return CustomSegmentTab<T>(
      key: key,
      items: tabs.map((tab) {
        return CustomSegmentTabItem<T>(
          value: tab as T,
          label: tab,
          leading: leadingBuilder != null ? leadingBuilder(tab) : null,
          iconData: iconBuilder != null ? iconBuilder(tab) : null,
          trailing: trailingBuilder != null ? trailingBuilder(tab) : null,
          enabled: enabledBuilder != null ? enabledBuilder(tab) : true,
          tooltip: tooltipBuilder != null ? tooltipBuilder(tab) : null,
          padding: paddingBuilder != null ? paddingBuilder(tab) : null,
        );
      }).toList(),
      selectedValue: selectedTab as T,
      onTabSelected: (T val) => onTabSelected(val as String),
      height: height,
      width: width,
      itemWidth: itemWidth,
      isExpanded: isExpanded,
      isScrollable: isScrollable,
      scrollPhysics: scrollPhysics,
      scrollController: scrollController,
      tabSpacing: tabSpacing,
      padding: padding,
      itemPadding: itemPadding,
      itemAlignment: itemAlignment,
      mainAxisSize: mainAxisSize,
      backgroundColor: backgroundColor,
      borderRadius: borderRadius,
      border: border,
      shadows: shadows,
      decoration: decoration,
      selectedBackgroundColor: selectedBackgroundColor,
      unselectedBackgroundColor: unselectedBackgroundColor,
      selectedForegroundColor: selectedForegroundColor,
      unselectedForegroundColor: unselectedForegroundColor,
      selectedTextStyle: selectedTextStyle,
      unselectedTextStyle: unselectedTextStyle,
      tabBorderRadius: tabBorderRadius,
      selectedBorder: selectedBorder,
      unselectedBorder: unselectedBorder,
      selectedShadow: selectedShadow,
      unselectedShadow: unselectedShadow,
      iconSpacing: iconSpacing,
      trailingSpacing: trailingSpacing,
      iconSize: iconSize,
      animateTransitions: animateTransitions,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
      hoverColor: hoverColor,
      splashColor: splashColor,
      disabledOpacity: disabledOpacity,
      itemBuilder: itemBuilder != null
          ? (ctx, item, isSelected) => itemBuilder(
              ctx,
              CustomSegmentTabItem<String>(
                value: item.value as String,
                label: item.label,
                labelWidget: item.labelWidget,
                leading: item.leading,
                iconData: item.iconData,
                trailing: item.trailing,
                badge: item.badge,
                customWidget: item.customWidget,
                enabled: item.enabled,
                tooltip: item.tooltip,
                padding: item.padding,
                width: item.width,
                flex: item.flex,
                selectedBackgroundColor: item.selectedBackgroundColor,
                unselectedBackgroundColor: item.unselectedBackgroundColor,
                selectedForegroundColor: item.selectedForegroundColor,
                unselectedForegroundColor: item.unselectedForegroundColor,
                selectedTextStyle: item.selectedTextStyle,
                unselectedTextStyle: item.unselectedTextStyle,
                borderRadius: item.borderRadius,
                selectedBorder: item.selectedBorder,
                unselectedBorder: item.unselectedBorder,
                selectedShadow: item.selectedShadow,
              ),
              isSelected,
            )
          : null,
    );
  }

  /// List of segment tab definitions.
  final List<CustomSegmentTabItem<T>> items;

  /// Current active/selected tab value.
  final T selectedValue;

  /// Callback invoked when a tab is tapped.
  final ValueChanged<T> onTabSelected;

  /// Overall control height (defaults to 44.0). Pass `null` for intrinsic content height.
  final double? height;

  /// Optional fixed width for the entire segmented control container.
  final double? width;

  /// Optional uniform width for each tab item.
  final double? itemWidth;

  /// If `true`, segments expand proportionally to fill available container width.
  final bool isExpanded;

  /// If `true`, tabs scroll horizontally if they exceed available width.
  final bool isScrollable;

  /// Physics for horizontal scrolling when [isScrollable] is true.
  final ScrollPhysics? scrollPhysics;

  /// Controller for horizontal scrolling when [isScrollable] is true.
  final ScrollController? scrollController;

  /// Spacing between consecutive segment tabs. Defaults to 4.0.
  final double tabSpacing;

  /// Outer padding inside the segmented control container. Defaults to `EdgeInsets.all(4)`.
  final EdgeInsetsGeometry padding;

  /// Inner padding applied to each tab item. Defaults to `EdgeInsets.symmetric(horizontal: 20)`.
  final EdgeInsetsGeometry itemPadding;

  /// Content alignment inside each tab item. Defaults to `Alignment.center`.
  final Alignment itemAlignment;

  /// Main axis sizing of the tab row. Defaults to [MainAxisSize.min].
  final MainAxisSize mainAxisSize;

  /// Background color of the outer container track.
  final Color? backgroundColor;

  /// Border radius of the outer container. Defaults to `BorderRadius.circular(14)`.
  final BorderRadius? borderRadius;

  /// Border outline for the outer container track.
  final BoxBorder? border;

  /// Drop shadows for the outer container track.
  final List<BoxShadow>? shadows;

  /// Complete override for the outer container decoration.
  final Decoration? decoration;

  /// Fill color of the selected tab. Defaults to `theme.colorScheme.primary` / `AppColors.primaryDark`.
  final Color? selectedBackgroundColor;

  /// Fill color of unselected tabs. Defaults to `Colors.transparent`.
  final Color? unselectedBackgroundColor;

  /// Text and icon color of the selected tab. Defaults to `theme.colorScheme.onPrimary` / `AppColors.lightSurface`.
  final Color? selectedForegroundColor;

  /// Text and icon color of unselected tabs. Defaults to `theme.colorScheme.onSurface`.
  final Color? unselectedForegroundColor;

  /// Text style of the selected tab. Defaults to `AppTypography.r13` medium.
  final TextStyle? selectedTextStyle;

  /// Text style of unselected tabs. Defaults to `AppTypography.r13` medium.
  final TextStyle? unselectedTextStyle;

  /// Corner radius of individual tabs. Defaults to `BorderRadius.circular(AppRadius.input)`.
  final BorderRadius? tabBorderRadius;

  /// Outline border for the active tab.
  final BoxBorder? selectedBorder;

  /// Outline border for inactive tabs.
  final BoxBorder? unselectedBorder;

  /// Elevation / box shadow for the active tab.
  final List<BoxShadow>? selectedShadow;

  /// Elevation / box shadow for inactive tabs.
  final List<BoxShadow>? unselectedShadow;

  /// Spacing between leading icon and label. Defaults to 8.0.
  final double iconSpacing;

  /// Spacing between label and trailing widget / badge. Defaults to 10.0.
  final double trailingSpacing;

  /// Default icon size. Defaults to 16.0.
  final double iconSize;

  /// Whether active state changes animate smoothly. Defaults to `true`.
  final bool animateTransitions;

  /// Duration of animated transitions. Defaults to 200ms.
  final Duration animationDuration;

  /// Curve of animated transitions. Defaults to [Curves.easeInOut].
  final Curve animationCurve;

  /// Custom hover color for tab items.
  final Color? hoverColor;

  /// Custom splash color for tab items.
  final Color? splashColor;

  /// Opacity multiplier applied to disabled tabs. Defaults to 0.45.
  final double disabledOpacity;

  /// Custom widget builder allowing callers to take total control over tab rendering.
  final Widget Function(
    BuildContext context,
    CustomSegmentTabItem<T> item,
    bool isSelected,
  )?
  itemBuilder;

  /// Dynamic resolver for leading widget per tab item.
  final Widget Function(
    BuildContext context,
    CustomSegmentTabItem<T> item,
    bool isSelected,
  )?
  leadingBuilder;

  /// Dynamic resolver for trailing widget per tab item.
  final Widget Function(
    BuildContext context,
    CustomSegmentTabItem<T> item,
    bool isSelected,
  )?
  trailingBuilder;

  // ---------------------------------------------------------------------------
  // Helper: Resolve Icon Widget
  // ---------------------------------------------------------------------------
  Widget? _resolveIcon({
    dynamic iconData,
    Widget? customWidget,
    required double size,
    required Color color,
  }) {
    if (customWidget != null) return customWidget;
    if (iconData == null) return null;

    if (iconData is FaIconData) {
      return FaIcon(iconData, size: size, color: color);
    } else if (iconData is IconData) {
      return Icon(iconData, size: size, color: color);
    } else if (iconData is Widget) {
      return iconData;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Build Individual Tab
  // ---------------------------------------------------------------------------
  Widget _buildTab(BuildContext context, CustomSegmentTabItem<T> item) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = item.value == selectedValue;

    // Use custom itemBuilder if provided by caller
    if (itemBuilder != null) {
      final customBuilt = itemBuilder!(context, item, isSelected);
      return _wrapInteractivity(
        context: context,
        item: item,
        child: customBuilt,
        effectiveRadius:
            item.borderRadius ??
            tabBorderRadius ??
            BorderRadius.circular(AppRadius.input),
      );
    }

    // Resolve color tokens
    final effectiveSelectedBg =
        item.selectedBackgroundColor ??
        selectedBackgroundColor ??
        (isDark ? theme.colorScheme.primary : AppColors.primaryDark);

    final effectiveUnselectedBg =
        item.unselectedBackgroundColor ??
        unselectedBackgroundColor ??
        Colors.transparent;

    final effectiveSelectedFg =
        item.selectedForegroundColor ??
        selectedForegroundColor ??
        (isDark ? theme.colorScheme.onPrimary : AppColors.lightSurface);

    final effectiveUnselectedFg =
        item.unselectedForegroundColor ??
        unselectedForegroundColor ??
        theme.colorScheme.onSurface;

    final currentFg = isSelected ? effectiveSelectedFg : effectiveUnselectedFg;

    // Resolve typography
    final effectiveTextStyle = isSelected
        ? (item.selectedTextStyle ??
              selectedTextStyle ??
              AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
                color: effectiveSelectedFg,
              ))
        : (item.unselectedTextStyle ??
              unselectedTextStyle ??
              AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
                color: effectiveUnselectedFg,
              ));

    // Resolve icons and widgets
    final dynamic leadingSource = leadingBuilder != null
        ? leadingBuilder!(context, item, isSelected)
        : (item.leading ?? item.iconData);

    final resolvedLeading = _resolveIcon(
      customWidget: leadingSource is Widget ? leadingSource : null,
      iconData: leadingSource is! Widget ? leadingSource : null,
      size: iconSize,
      color: currentFg,
    );

    final Widget? resolvedTrailing = trailingBuilder != null
        ? trailingBuilder!(context, item, isSelected)
        : (item.trailing ?? item.badge);

    final effectiveRadius =
        item.borderRadius ??
        tabBorderRadius ??
        BorderRadius.circular(AppRadius.input);

    final effectivePadding = item.padding ?? itemPadding;

    // Inner Tab Content
    Widget tabInner;
    if (item.customWidget != null) {
      tabInner = item.customWidget!;
    } else {
      tabInner = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (resolvedLeading != null) ...[
            resolvedLeading,
            SizedBox(width: iconSpacing),
          ],
          if (item.labelWidget != null)
            item.labelWidget!
          else if (item.label != null)
            Text(item.label!, style: effectiveTextStyle),
          if (resolvedTrailing != null) ...[
            SizedBox(width: trailingSpacing),
            resolvedTrailing,
          ],
        ],
      );
    }

    // Tab Container styling
    final effectiveBg = isSelected
        ? effectiveSelectedBg
        : effectiveUnselectedBg;
    final effectiveBorder = isSelected
        ? (item.selectedBorder ?? selectedBorder)
        : (item.unselectedBorder ?? unselectedBorder);
    final effectiveShadow = isSelected
        ? (item.selectedShadow ?? selectedShadow)
        : unselectedShadow;

    Widget container;
    if (animateTransitions) {
      container = AnimatedContainer(
        duration: animationDuration,
        curve: animationCurve,
        height: height,
        width: item.width ?? itemWidth,
        padding: effectivePadding,
        alignment: itemAlignment,
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: effectiveRadius,
          border: effectiveBorder,
          boxShadow: effectiveShadow,
        ),
        child: tabInner,
      );
    } else {
      container = Container(
        height: height,
        width: item.width ?? itemWidth,
        padding: effectivePadding,
        alignment: itemAlignment,
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: effectiveRadius,
          border: effectiveBorder,
          boxShadow: effectiveShadow,
        ),
        child: tabInner,
      );
    }

    return _wrapInteractivity(
      context: context,
      item: item,
      child: container,
      effectiveRadius: effectiveRadius,
    );
  }

  // ---------------------------------------------------------------------------
  // Wrap Tab with InkWell, Opacity & Tooltip
  // ---------------------------------------------------------------------------
  Widget _wrapInteractivity({
    required BuildContext context,
    required CustomSegmentTabItem<T> item,
    required Widget child,
    required BorderRadius effectiveRadius,
  }) {
    final theme = Theme.of(context);
    final effectiveHover =
        hoverColor ??
        (theme.brightness == Brightness.dark
            ? AppColors.hoverDark
            : AppColors.hoverLight);

    Widget interactive = InkWell(
      onTap: item.enabled ? () => onTabSelected(item.value) : null,
      borderRadius: effectiveRadius,
      hoverColor: effectiveHover,
      splashColor: splashColor,
      child: child,
    );

    if (!item.enabled) {
      interactive = Opacity(opacity: disabledOpacity, child: interactive);
    }

    if (item.tooltip != null && item.tooltip!.isNotEmpty) {
      interactive = Tooltip(message: item.tooltip!, child: interactive);
    }

    return interactive;
  }

  // ---------------------------------------------------------------------------
  // Root Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveTrackBg =
        backgroundColor ??
        (isDark
            ? theme.colorScheme.surfaceContainerHighest
            : AppColors.lightInputBackground);

    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(14.0);

    // Build list of segments with spacing
    final segmentWidgets = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      Widget builtTab = _buildTab(context, item);

      if (isExpanded) {
        builtTab = Expanded(flex: item.flex, child: builtTab);
      }

      segmentWidgets.add(builtTab);

      if (i < items.length - 1 && tabSpacing > 0) {
        segmentWidgets.add(SizedBox(width: tabSpacing));
      }
    }

    Widget content = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : mainAxisSize,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: segmentWidgets,
    );

    if (isScrollable) {
      content = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: scrollPhysics,
        controller: scrollController,
        child: content,
      );
    }

    return Container(
      width: width,
      padding: padding,
      decoration:
          decoration ??
          BoxDecoration(
            color: effectiveTrackBg,
            borderRadius: effectiveBorderRadius,
            border: border,
            boxShadow: shadows,
          ),
      child: content,
    );
  }
}
