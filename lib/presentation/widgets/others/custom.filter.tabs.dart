import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Model representing an individual tab item in [CustomFilterTabs].
class CustomFilterTabItem<T> {
  const CustomFilterTabItem({
    required this.value,
    required this.label,
    this.count,
    this.iconData,
    this.icon,
    this.trailingIconData,
    this.trailingIcon,
    this.enabled = true,
    this.tooltip,
    this.customBadge,
  });

  /// The underlying value represented by this tab.
  final T value;

  /// Display text label for the tab.
  final String label;

  /// Optional item count/badge number displayed next to the label.
  final int? count;

  /// Convenient IconData, FaIconData, or Widget for leading icon.
  final dynamic iconData;

  /// Custom leading icon widget (overrides [iconData]).
  final Widget? icon;

  /// Convenient IconData, FaIconData, or Widget for trailing icon.
  final dynamic trailingIconData;

  /// Custom trailing icon widget (overrides [trailingIconData]).
  final Widget? trailingIcon;

  /// Whether this tab is interactive.
  final bool enabled;

  /// Optional tooltip shown on hover.
  final String? tooltip;

  /// Custom widget override for the count badge.
  final Widget? customBadge;
}

/// A modern, responsive, and theme-driven filter tabs component for Subsyra.
///
/// Features:
/// - Horizontal scrollable or flex layout for lifecycle/status filter pills.
/// - Active selection styling with theme-driven background (`theme.colorScheme.primary`)
///   and foreground (`theme.colorScheme.onPrimary`).
/// - Unselected styling using `theme.colorScheme.surfaceContainerHighest`.
/// - Built-in count badges with subtle opacity scaling.
/// - Supports both generic typed items ([CustomFilterTabItem]) and a quick
///   [CustomFilterTabs.fromStrings] constructor.
/// - Smooth animated transitions when tab selection changes.
class CustomFilterTabs<T> extends StatelessWidget {
  const CustomFilterTabs({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.onTabSelected,
    this.height = 44.0,
    this.itemSpacing = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.contentPadding = EdgeInsets.zero,
    this.borderRadius,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.selectedCountColor,
    this.unselectedCountColor,
    this.selectedTextStyle,
    this.unselectedTextStyle,
    this.countTextStyle,
    this.badgeSpacing = 8.0,
    this.iconSpacing = 8.0,
    this.iconSize = 14.0,
    this.hoverColor,
    this.isScrollable = true,
    this.scrollPhysics,
    this.scrollController,
    this.showCount = true,
    this.selectedBorder,
    this.unselectedBorder,
    this.animateTransitions = true,
    this.animationDuration = const Duration(milliseconds: 180),
  });

  /// Factory constructor for quickly building filter tabs from a list of strings.
  factory CustomFilterTabs.fromStrings({
    Key? key,
    required List<String> tabs,
    required String? selectedTab,
    required ValueChanged<String> onTabSelected,
    int? Function(String tab)? countBuilder,
    dynamic Function(String tab)? iconBuilder,
    bool Function(String tab)? enabledBuilder,
    String? Function(String tab)? tooltipBuilder,
    double height = 44.0,
    double itemSpacing = 8.0,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 16),
    EdgeInsetsGeometry contentPadding = EdgeInsets.zero,
    BorderRadius? borderRadius,
    Color? selectedBackgroundColor,
    Color? unselectedBackgroundColor,
    Color? selectedForegroundColor,
    Color? unselectedForegroundColor,
    Color? selectedCountColor,
    Color? unselectedCountColor,
    TextStyle? selectedTextStyle,
    TextStyle? unselectedTextStyle,
    TextStyle? countTextStyle,
    double badgeSpacing = 8.0,
    double iconSpacing = 8.0,
    double iconSize = 14.0,
    Color? hoverColor,
    bool isScrollable = true,
    ScrollPhysics? scrollPhysics,
    ScrollController? scrollController,
    bool showCount = true,
    BoxBorder? selectedBorder,
    BoxBorder? unselectedBorder,
    bool animateTransitions = true,
    Duration animationDuration = const Duration(milliseconds: 180),
  }) {
    return CustomFilterTabs<T>(
      key: key,
      items: tabs.map((tab) {
        final dynamic icon = iconBuilder != null ? iconBuilder(tab) : null;
        return CustomFilterTabItem<T>(
          value: tab as T,
          label: tab,
          count: countBuilder != null ? countBuilder(tab) : null,
          iconData: icon,
          enabled: enabledBuilder != null ? enabledBuilder(tab) : true,
          tooltip: tooltipBuilder != null ? tooltipBuilder(tab) : null,
        );
      }).toList(),
      selectedItem: selectedTab != null ? (selectedTab as T) : null,
      onTabSelected: (T val) => onTabSelected(val as String),
      height: height,
      itemSpacing: itemSpacing,
      padding: padding,
      contentPadding: contentPadding,
      borderRadius: borderRadius,
      selectedBackgroundColor: selectedBackgroundColor,
      unselectedBackgroundColor: unselectedBackgroundColor,
      selectedForegroundColor: selectedForegroundColor,
      unselectedForegroundColor: unselectedForegroundColor,
      selectedCountColor: selectedCountColor,
      unselectedCountColor: unselectedCountColor,
      selectedTextStyle: selectedTextStyle,
      unselectedTextStyle: unselectedTextStyle,
      countTextStyle: countTextStyle,
      badgeSpacing: badgeSpacing,
      iconSpacing: iconSpacing,
      iconSize: iconSize,
      hoverColor: hoverColor,
      isScrollable: isScrollable,
      scrollPhysics: scrollPhysics,
      scrollController: scrollController,
      showCount: showCount,
      selectedBorder: selectedBorder,
      unselectedBorder: unselectedBorder,
      animateTransitions: animateTransitions,
      animationDuration: animationDuration,
    );
  }

  /// List of tab definitions.
  final List<CustomFilterTabItem<T>> items;

  /// The currently active/selected value.
  final T? selectedItem;

  /// Callback fired when an interactive tab is clicked.
  final ValueChanged<T> onTabSelected;

  /// Fixed height for each tab pill (default: 44.0).
  final double height;

  /// Spacing between adjacent tabs (default: 8.0).
  final double itemSpacing;

  /// Internal horizontal/vertical padding inside each tab pill.
  final EdgeInsetsGeometry padding;

  /// External padding around the entire tab bar container.
  final EdgeInsetsGeometry contentPadding;

  /// Border radius of the tab pill (defaults to `AppRadius.input`).
  final BorderRadius? borderRadius;

  /// Active tab background color (defaults to `theme.colorScheme.primary`).
  final Color? selectedBackgroundColor;

  /// Inactive tab background color (defaults to `theme.colorScheme.surfaceContainerHighest`).
  final Color? unselectedBackgroundColor;

  /// Active tab foreground/label color (defaults to `theme.colorScheme.onPrimary`).
  final Color? selectedForegroundColor;

  /// Inactive tab foreground/label color (defaults to `theme.colorScheme.onSurface`).
  final Color? unselectedForegroundColor;

  /// Active tab count badge text color.
  final Color? selectedCountColor;

  /// Inactive tab count badge text color.
  final Color? unselectedCountColor;

  /// Optional custom text style for selected label.
  final TextStyle? selectedTextStyle;

  /// Optional custom text style for unselected label.
  final TextStyle? unselectedTextStyle;

  /// Optional custom text style for count badge.
  final TextStyle? countTextStyle;

  /// Space between the label text and the count badge (default: 8.0).
  final double badgeSpacing;

  /// Space between icon and label text (default: 8.0).
  final double iconSpacing;

  /// Size of leading/trailing icons (default: 14.0).
  final double iconSize;

  /// Hover overlay color.
  final Color? hoverColor;

  /// Whether tabs are horizontally scrollable when overflowing parent width.
  final bool isScrollable;

  /// Scroll physics for horizontal scrolling.
  final ScrollPhysics? scrollPhysics;

  /// Controller for scroll view.
  final ScrollController? scrollController;

  /// Whether to render the count badge if count is non-null.
  final bool showCount;

  /// Border outline for active tab.
  final BoxBorder? selectedBorder;

  /// Border outline for inactive tab.
  final BoxBorder? unselectedBorder;

  /// Whether to animate selection state changes.
  final bool animateTransitions;

  /// Duration for tab animation transitions.
  final Duration animationDuration;

  static Widget? _resolveIcon({
    Widget? customWidget,
    dynamic iconData,
    double size = 14.0,
    Color? color,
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

  Widget _buildTab(
    BuildContext context,
    CustomFilterTabItem<T> item,
    bool isSelected,
  ) {
    final theme = Theme.of(context);
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);

    final effectiveSelectedBg =
        selectedBackgroundColor ?? theme.colorScheme.primary;
    final effectiveUnselectedBg =
        unselectedBackgroundColor ?? theme.colorScheme.surfaceContainerHighest;

    final effectiveSelectedFg =
        selectedForegroundColor ?? theme.colorScheme.onPrimary;
    final effectiveUnselectedFg =
        unselectedForegroundColor ?? theme.colorScheme.onSurface;

    final effectiveSelectedCountColor = selectedCountColor ??
        effectiveSelectedFg.withValues(alpha: 0.8);
    final effectiveUnselectedCountColor = unselectedCountColor ??
        effectiveUnselectedFg.withValues(alpha: 0.8);

    final currentFg = isSelected ? effectiveSelectedFg : effectiveUnselectedFg;

    final effectiveLabelStyle = isSelected
        ? (selectedTextStyle ??
            AppTypography.r13.copyWith(
              fontWeight: FontWeight.w500,
              color: effectiveSelectedFg,
            ))
        : (unselectedTextStyle ??
            AppTypography.r13.copyWith(
              fontWeight: FontWeight.w500,
              color: effectiveUnselectedFg,
            ));

    final effectiveCountStyle = (countTextStyle ?? AppTypography.r11).copyWith(
      color: isSelected
          ? effectiveSelectedCountColor
          : effectiveUnselectedCountColor,
    );

    final leadingIcon = _resolveIcon(
      customWidget: item.icon,
      iconData: item.iconData,
      size: iconSize,
      color: currentFg,
    );

    final trailingIcon = _resolveIcon(
      customWidget: item.trailingIcon,
      iconData: item.trailingIconData,
      size: iconSize,
      color: currentFg,
    );

    final Color effectiveHover = hoverColor ??
        (theme.brightness == Brightness.dark
            ? AppColors.hoverDark
            : AppColors.hoverLight);

    Widget tabContent = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          leadingIcon,
          SizedBox(width: iconSpacing),
        ],
        Text(
          item.label,
          style: effectiveLabelStyle,
        ),
        if (item.customBadge != null) ...[
          SizedBox(width: badgeSpacing),
          item.customBadge!,
        ] else if (showCount && item.count != null) ...[
          SizedBox(width: badgeSpacing),
          Text(
            '${item.count}',
            style: effectiveCountStyle,
          ),
        ],
        if (trailingIcon != null) ...[
          SizedBox(width: iconSpacing),
          trailingIcon,
        ],
      ],
    );

    Widget container;
    if (animateTransitions) {
      container = AnimatedContainer(
        duration: animationDuration,
        curve: Curves.easeInOut,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: isSelected ? effectiveSelectedBg : effectiveUnselectedBg,
          borderRadius: effectiveRadius,
          border: isSelected ? selectedBorder : unselectedBorder,
        ),
        child: tabContent,
      );
    } else {
      container = Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: isSelected ? effectiveSelectedBg : effectiveUnselectedBg,
          borderRadius: effectiveRadius,
          border: isSelected ? selectedBorder : unselectedBorder,
        ),
        child: tabContent,
      );
    }

    Widget interactiveTab = InkWell(
      onTap: item.enabled ? () => onTabSelected(item.value) : null,
      borderRadius: effectiveRadius,
      hoverColor: effectiveHover,
      child: container,
    );

    if (item.tooltip != null && item.tooltip!.isNotEmpty) {
      interactiveTab = Tooltip(
        message: item.tooltip!,
        child: interactiveTab,
      );
    }

    return interactiveTab;
  }

  @override
  Widget build(BuildContext context) {
    final tabWidgets = <Widget>[];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final isSelected = item.value == selectedItem;

      final tab = _buildTab(context, item, isSelected);

      if (i < items.length - 1) {
        tabWidgets.add(
          Padding(
            padding: EdgeInsets.only(right: itemSpacing),
            child: tab,
          ),
        );
      } else {
        tabWidgets.add(tab);
      }
    }

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: tabWidgets,
    );

    if (contentPadding != EdgeInsets.zero) {
      content = Padding(
        padding: contentPadding,
        child: content,
      );
    }

    if (isScrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: scrollPhysics,
        controller: scrollController,
        child: content,
      );
    }

    return content;
  }
}
