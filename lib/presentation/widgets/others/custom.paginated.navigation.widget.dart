import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.outlined.button.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.primary.button.dart';

/// A modern, reusable pagination controls widget for tables and paginated lists.
///
/// Implements Subsyra's design tokens:
/// - Previous and Next navigation buttons with chevron icons
/// - Highlighted active page button with primary theme color
/// - Outlined inactive page buttons with theme surface color
/// - Smart ellipsis indicator when total pages exceed [maxVisiblePages]
/// - Built-in tooltips and customizable dimensions.
class CustomPaginatedNavigationWidget extends StatelessWidget {
  const CustomPaginatedNavigationWidget({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.onPageChanged,
    this.onPreviousPage,
    this.onNextPage,
    this.buttonWidth = 32.0,
    this.buttonHeight = 32.0,
    this.spacing = 6.0,
    this.iconSize = 14.0,
    this.fontSize = 12.0,
    this.borderRadius,
    this.previousTooltip = 'Previous Page',
    this.nextTooltip = 'Next Page',
    this.previousIconData = LucideIcons.chevronLeft,
    this.nextIconData = LucideIcons.chevronRight,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.showPageNumbers = true,
    this.showPrevNextButtons = true,
    this.maxVisiblePages = 7,
    this.ellipsisText = '…',
  });

  /// The 1-based index of the currently active page.
  final int currentPage;

  /// Total count of pages available.
  final int totalPages;

  /// Callback fired when any page number is selected.
  final ValueChanged<int>? onPageChanged;

  /// Explicit callback for the "Previous" action.
  /// If null and [onPageChanged] is supplied, falls back to `onPageChanged(currentPage - 1)`.
  final VoidCallback? onPreviousPage;

  /// Explicit callback for the "Next" action.
  /// If null and [onPageChanged] is supplied, falls back to `onPageChanged(currentPage + 1)`.
  final VoidCallback? onNextPage;

  /// Width constraint for each page button (default: 32.0).
  final double buttonWidth;

  /// Height constraint for each page button (default: 32.0).
  final double buttonHeight;

  /// Spacing between adjacent buttons (default: 6.0).
  final double spacing;

  /// Size of previous and next chevron icons (default: 14.0).
  final double iconSize;

  /// Font size for numeric page labels (default: 12.0).
  final double fontSize;

  /// Border radius applied to every button (defaults to `AppRadius.chip`).
  final BorderRadius? borderRadius;

  /// Tooltip message for previous page button.
  final String previousTooltip;

  /// Tooltip message for next page button.
  final String nextTooltip;

  /// Icon for the previous page button.
  final dynamic previousIconData;

  /// Icon for the next page button.
  final dynamic nextIconData;

  /// Background color for the currently selected page button.
  final Color? selectedBackgroundColor;

  /// Foreground/text color for the currently selected page button.
  final Color? selectedForegroundColor;

  /// Foreground/text color for unselected page buttons.
  final Color? unselectedForegroundColor;

  /// Whether to render intermediate page numbers.
  final bool showPageNumbers;

  /// Whether to display previous/next chevron buttons.
  final bool showPrevNextButtons;

  /// Threshold after which page numbers are abbreviated with ellipses (default: 7).
  final int maxVisiblePages;

  /// Text representation for omitted page ranges.
  final String ellipsisText;

  /// Computes the list of page indices to display, inserting null where an ellipsis belongs.
  List<int?> _buildPageList() {
    if (totalPages <= 0) return const [];
    if (totalPages <= maxVisiblePages) {
      return List.generate(totalPages, (index) => index + 1);
    }

    final pages = <int?>[];
    pages.add(1);

    int start = currentPage - 1;
    int end = currentPage + 1;

    if (currentPage <= 3) {
      start = 2;
      end = 4;
    } else if (currentPage >= totalPages - 2) {
      start = totalPages - 3;
      end = totalPages - 1;
    }

    if (start > 2) {
      pages.add(null);
    }

    for (int i = start; i <= end; i++) {
      if (i > 1 && i < totalPages) {
        pages.add(i);
      }
    }

    if (end < totalPages - 1) {
      pages.add(null);
    }

    if (totalPages > 1) {
      pages.add(totalPages);
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 0) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.chip);

    final effectiveSelectedBg =
        selectedBackgroundColor ?? theme.colorScheme.primary;
    final effectiveSelectedFg =
        selectedForegroundColor ?? theme.colorScheme.onPrimary;
    final effectiveUnselectedFg =
        unselectedForegroundColor ?? theme.colorScheme.onSurface;

    final canGoPrevious = currentPage > 1;
    VoidCallback? effectivePrevAction;
    if (canGoPrevious) {
      if (onPreviousPage != null) {
        effectivePrevAction = onPreviousPage;
      } else if (onPageChanged != null) {
        effectivePrevAction = () => onPageChanged!(currentPage - 1);
      }
    }

    final canGoNext = currentPage < totalPages;
    VoidCallback? effectiveNextAction;
    if (canGoNext) {
      if (onNextPage != null) {
        effectiveNextAction = onNextPage;
      } else if (onPageChanged != null) {
        effectiveNextAction = () => onPageChanged!(currentPage + 1);
      }
    }

    final controls = <Widget>[];

    // 1. Previous Page Button
    if (showPrevNextButtons) {
      controls.add(
        CustomOutlinedButton(
          width: buttonWidth,
          height: buttonHeight,
          iconData: previousIconData,
          iconSize: iconSize,
          tooltip: previousTooltip,
          enabled: canGoPrevious && effectivePrevAction != null,
          onPressed: effectivePrevAction,
          padding: EdgeInsets.zero,
          borderRadius: effectiveRadius,
        ),
      );
    }

    // 2. Page Numbers
    if (showPageNumbers) {
      final pageList = _buildPageList();

      for (final pageNumber in pageList) {
        if (controls.isNotEmpty) {
          controls.add(SizedBox(width: spacing));
        }

        if (pageNumber == null) {
          // Ellipsis Indicator
          controls.add(
            SizedBox(
              width: buttonWidth,
              height: buttonHeight,
              child: Center(
                child: Text(
                  ellipsisText,
                  style: AppTypography.r12.copyWith(
                    color: effectiveUnselectedFg.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        } else if (pageNumber == currentPage) {
          // Active Page Button
          controls.add(
            CustomPrimaryButton(
              text: '$pageNumber',
              width: buttonWidth,
              height: buttonHeight,
              padding: EdgeInsets.zero,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              borderRadius: effectiveRadius,
              backgroundColor: effectiveSelectedBg,
              foregroundColor: effectiveSelectedFg,
            ),
          );
        } else {
          // Inactive Page Button
          controls.add(
            CustomOutlinedButton(
              text: '$pageNumber',
              width: buttonWidth,
              height: buttonHeight,
              padding: EdgeInsets.zero,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              borderRadius: effectiveRadius,
              foregroundColor: effectiveUnselectedFg,
              onPressed: onPageChanged != null
                  ? () => onPageChanged!(pageNumber)
                  : null,
            ),
          );
        }
      }
    }

    // 3. Next Page Button
    if (showPrevNextButtons) {
      if (controls.isNotEmpty) {
        controls.add(SizedBox(width: spacing));
      }

      controls.add(
        CustomOutlinedButton(
          width: buttonWidth,
          height: buttonHeight,
          iconData: nextIconData,
          iconSize: iconSize,
          tooltip: nextTooltip,
          enabled: canGoNext && effectiveNextAction != null,
          onPressed: effectiveNextAction,
          padding: EdgeInsets.zero,
          borderRadius: effectiveRadius,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: controls,
    );
  }
}
