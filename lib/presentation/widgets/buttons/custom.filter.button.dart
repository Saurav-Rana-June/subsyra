import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/others/custom.search.bar.widget.dart';

/// A modern, fully customizable, theme-driven filter dropdown button component for Subsyra.
///
/// Features:
/// - Rounded neutral pill/container with customizable control dimensions (default 44px height).
/// - Material 3 `PopupMenuButton` integration displaying an elegant dropdown menu.
/// - Integrated interactive Search bar support via [CustomSearchBarWidget] with [enableSearch],
///   [searchController], [searchHintText], [onSearchChanged], and [searchFilter].
/// - Custom item widget rendering via [itemWidgetBuilder] for rich multi-line options with
///   avatars, icons, badges, or subtitles.
/// - Complete low-level popup entry override via [customItemBuilder].
/// - Checkmark indicator for selected options and customizable menu constraints/styling.
/// - Fully generic (`CustomFilterButton<T>`) supporting strings, enums, or custom models.
class CustomFilterButton<T> extends StatelessWidget {
  const CustomFilterButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.value,
    this.label,
    this.labelWidget,
    this.icon,
    this.trailingIcon = LucideIcons.chevronDown,
    this.showTrailingIcon = true,
    this.width,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.spacing = 16.0,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.borderColor,
    this.borderWidth,
    this.textStyle,
    this.iconColor,
    this.itemLabelBuilder,
    this.itemWidgetBuilder,
    this.customItemBuilder,
    this.itemHeight = 40.0,
    this.showCheckmark = true,
    this.enableSearch = false,
    this.searchController,
    this.searchHintText = 'Search...',
    this.onSearchChanged,
    this.searchFilter,
    this.searchWidget,
    this.searchFillColor,
    this.searchPadding,
    this.emptySearchWidget,
    this.emptySearchText = 'No items found',
    this.menuWidth,
    this.menuMaxHeight = 320.0,
    this.menuBackgroundColor,
    this.menuBorderRadius,
    this.menuBorder,
    this.menuElevation = 8.0,
    this.offset,
    this.tooltip = '',
  });

  /// The list of selectable filter items rendered in the dropdown menu.
  final List<T> items;

  /// Callback invoked when a filter option is tapped.
  final ValueChanged<T> onSelected;

  /// The currently active/selected value.
  final T? value;

  /// Optional fixed label shown on the button face (overrides selected item display).
  final String? label;

  /// Custom widget replacing the label on the button face.
  final Widget? labelWidget;

  /// Optional leading icon displayed before the label (e.g. [LucideIcons.filter]).
  final IconData? icon;

  /// Trailing chevron or arrow icon (defaults to [LucideIcons.chevronDown]).
  final IconData? trailingIcon;

  /// Whether to show the trailing chevron icon.
  final bool showTrailingIcon;

  /// Explicit button width.
  final double? width;

  /// Height of the filter button container (default: 44.0).
  final double height;

  /// Internal padding of the button container.
  final EdgeInsetsGeometry padding;

  /// Spacing between the text label and the trailing chevron icon.
  final double spacing;

  /// Background surface color of the button (defaults to `theme.colorScheme.surfaceContainerHighest`).
  final Color? backgroundColor;

  /// Border radius of the button container (defaults to `AppRadius.input`).
  final BorderRadius? borderRadius;

  /// Optional outline border for the button.
  final BoxBorder? border;

  /// Optional outline border color for the button.
  final Color? borderColor;

  /// Optional outline border width.
  final double? borderWidth;

  /// Text style for the button label.
  final TextStyle? textStyle;

  /// Color of leading icon and trailing chevron.
  final Color? iconColor;

  /// Optional builder to convert each item of type [T] to a human-readable display string.
  final String Function(T item)? itemLabelBuilder;

  /// Custom widget builder for rendering rich menu items (e.g. avatars, subtitles).
  final Widget Function(BuildContext context, T item, bool isSelected)?
  itemWidgetBuilder;

  /// Complete override of the popup menu entries.
  final List<PopupMenuEntry<T>> Function(BuildContext context)?
  customItemBuilder;

  /// Height of individual menu items (default: 40.0).
  final double itemHeight;

  /// Whether to show a checkmark icon beside the selected item.
  final bool showCheckmark;

  /// Whether to render an interactive search bar at the top of the dropdown menu.
  final bool enableSearch;

  /// Optional controller for the search bar.
  final TextEditingController? searchController;

  /// Placeholder hint text for the search bar (defaults to `'Search...'`).
  final String searchHintText;

  /// Callback when search query changes.
  final ValueChanged<String>? onSearchChanged;

  /// Custom predicate to filter items by query string.
  final bool Function(T item, String query)? searchFilter;

  /// Optional custom search bar widget override.
  final Widget? searchWidget;

  /// Background color of the search bar input.
  final Color? searchFillColor;

  /// Padding around the search bar in the popup menu.
  final EdgeInsetsGeometry? searchPadding;

  /// Custom widget shown when search results are empty.
  final Widget? emptySearchWidget;

  /// Text displayed when search yields no matches (defaults to `'No items found'`).
  final String emptySearchText;

  /// Explicit width of the dropdown menu popup.
  final double? menuWidth;

  /// Maximum height of the scrollable items list inside the menu (default: 320.0).
  final double menuMaxHeight;

  /// Background color of the dropdown menu overlay.
  final Color? menuBackgroundColor;

  /// Corner radius of the dropdown menu overlay.
  final BorderRadius? menuBorderRadius;

  /// Border outline for the dropdown menu overlay.
  final BorderSide? menuBorder;

  /// Shadow elevation for the dropdown menu overlay (default: 8.0).
  final double menuElevation;

  /// Positional offset for the dropdown menu popup.
  final Offset? offset;

  /// Tooltip message for the dropdown button (empty string disables default tooltip).
  final String tooltip;

  String _formatItem(T item) {
    if (itemLabelBuilder != null) {
      return itemLabelBuilder!(item);
    }
    return item.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.input);
    final effectiveBg =
        backgroundColor ?? theme.colorScheme.surfaceContainerHighest;
    final effectiveTextStyle =
        textStyle ??
        AppTypography.r12.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        );
    final effectiveIconColor = iconColor ?? theme.colorScheme.onSurface;

    final effectiveBorder =
        border ??
        (borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth ?? 1.0)
            : null);

    final String displayLabel =
        label ?? (value != null ? _formatItem(value as T) : 'Filter');

    return Theme(
      data: theme.copyWith(
        hoverColor: theme.brightness == Brightness.dark
            ? AppColors.hoverDark
            : AppColors.hoverLight,
      ),
      child: PopupMenuButton<T>(
        onSelected: onSelected,
        initialValue: value,
        tooltip: tooltip,
        elevation: menuElevation,
        offset: offset ?? Offset(0, height + 4),
        shape: RoundedRectangleBorder(
          borderRadius:
              menuBorderRadius ?? BorderRadius.circular(AppRadius.card),
          side:
              menuBorder ??
              BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
        color: menuBackgroundColor ?? theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        itemBuilder: (BuildContext menuContext) {
          if (customItemBuilder != null) {
            return customItemBuilder!(menuContext);
          }

          if (enableSearch) {
            return [
              _SearchablePopupMenuEntry<T>(
                items: items,
                value: value,
                searchHintText: searchHintText,
                searchFilter: searchFilter,
                searchWidget: searchWidget,
                searchFillColor: searchFillColor,
                searchPadding: searchPadding,
                itemWidgetBuilder: itemWidgetBuilder,
                itemLabelBuilder: itemLabelBuilder,
                onSearchChanged: onSearchChanged,
                searchController: searchController,
                emptySearchWidget: emptySearchWidget,
                emptySearchText: emptySearchText,
                menuWidth: menuWidth,
                menuMaxHeight: menuMaxHeight,
                showCheckmark: showCheckmark,
                itemHeight: itemHeight,
              ),
            ];
          }

          return items.map((T item) {
            final isSelected = item == value;

            if (itemWidgetBuilder != null) {
              return PopupMenuItem<T>(
                value: item,
                height: itemHeight,
                padding: EdgeInsets.zero,
                child: itemWidgetBuilder!(menuContext, item, isSelected),
              );
            }

            final itemText = _formatItem(item);
            return PopupMenuItem<T>(
              value: item,
              height: itemHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    itemText,
                    style: AppTypography.r13.copyWith(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  if (isSelected && showCheckmark) ...[
                    const SizedBox(width: 12),
                    Icon(
                      LucideIcons.check,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            );
          }).toList();
        },
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveBg,
            borderRadius: effectiveBorderRadius,
            border: effectiveBorder,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 14, color: effectiveIconColor),
                    const SizedBox(width: 8),
                  ],
                  if (labelWidget != null)
                    labelWidget!
                  else
                    Text(displayLabel, style: effectiveTextStyle),
                ],
              ),
              if (showTrailingIcon && trailingIcon != null) ...[
                SizedBox(width: spacing),
                Icon(trailingIcon, size: 14, color: effectiveIconColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Internal stateful popup menu entry that embeds a search field and a dynamically filtered items list.
class _SearchablePopupMenuEntry<T> extends PopupMenuEntry<T> {
  const _SearchablePopupMenuEntry({
    required this.items,
    required this.value,
    required this.searchHintText,
    required this.searchFilter,
    required this.searchWidget,
    required this.searchFillColor,
    required this.searchPadding,
    required this.itemWidgetBuilder,
    required this.itemLabelBuilder,
    required this.onSearchChanged,
    required this.searchController,
    required this.emptySearchWidget,
    required this.emptySearchText,
    required this.menuWidth,
    required this.menuMaxHeight,
    required this.showCheckmark,
    required this.itemHeight,
  });

  final List<T> items;
  final T? value;
  final String searchHintText;
  final bool Function(T item, String query)? searchFilter;
  final Widget? searchWidget;
  final Color? searchFillColor;
  final EdgeInsetsGeometry? searchPadding;
  final Widget Function(BuildContext context, T item, bool isSelected)?
  itemWidgetBuilder;
  final String Function(T item)? itemLabelBuilder;
  final ValueChanged<String>? onSearchChanged;
  final TextEditingController? searchController;
  final Widget? emptySearchWidget;
  final String emptySearchText;
  final double? menuWidth;
  final double menuMaxHeight;
  final bool showCheckmark;
  final double itemHeight;

  @override
  double get height => 100.0;

  @override
  bool represents(T? value) => false;

  @override
  State<_SearchablePopupMenuEntry<T>> createState() =>
      _SearchablePopupMenuEntryState<T>();
}

class _SearchablePopupMenuEntryState<T>
    extends State<_SearchablePopupMenuEntry<T>> {
  late final TextEditingController _controller;
  bool _isLocalController = false;

  @override
  void initState() {
    super.initState();
    if (widget.searchController != null) {
      _controller = widget.searchController!;
    } else {
      _controller = TextEditingController();
      _isLocalController = true;
    }
    _controller.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    if (mounted) {
      setState(() {});
    }
    widget.onSearchChanged?.call(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    if (_isLocalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  String _formatItem(T item) {
    if (widget.itemLabelBuilder != null) {
      return widget.itemLabelBuilder!(item);
    }
    return item.toString();
  }

  List<T> _filterItems() {
    final q = _controller.text.trim();
    if (q.isEmpty) return widget.items;

    if (widget.searchFilter != null) {
      return widget.items
          .where((item) => widget.searchFilter!(item, q))
          .toList();
    }

    final lower = q.toLowerCase();
    return widget.items.where((item) {
      return _formatItem(item).toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filterItems();
    final effectiveWidth = widget.menuWidth ?? 260.0;

    return SizedBox(
      width: effectiveWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Input Bar using CustomSearchBarWidget
          Padding(
            padding:
                widget.searchPadding ??
                const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child:
                widget.searchWidget ??
                CustomSearchBarWidget(
                  controller: _controller,
                  hintText: widget.searchHintText,
                  showClearButton: true,
                  autofocus: false,
                  fillColor:
                      widget.searchFillColor ?? AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 38,
                  ),
                  prefixIconSize: 15.0,
                  onChanged: (_) => _onQueryChanged(),
                ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.lightBorderSubtle,
          ),

          // Scrollable Items List
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.menuMaxHeight),
            child: filtered.isEmpty
                ? (widget.emptySearchWidget ??
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            widget.emptySearchText,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      ))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final item = filtered[idx];
                      final isSelected = item == widget.value;

                      return InkWell(
                        onTap: () => Navigator.of(context).pop(item),
                        child: widget.itemWidgetBuilder != null
                            ? widget.itemWidgetBuilder!(
                                context,
                                item,
                                isSelected,
                              )
                            : Container(
                                height: widget.itemHeight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatItem(item),
                                      style: AppTypography.r13.copyWith(
                                        color: isSelected
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                    if (isSelected && widget.showCheckmark)
                                      Icon(
                                        LucideIcons.check,
                                        size: 14,
                                        color: theme.colorScheme.primary,
                                      ),
                                  ],
                                ),
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
