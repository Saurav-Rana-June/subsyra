import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.filter.button.dart';
import 'package:subsyra/presentation/widgets/others/custom.paginated.navigation.widget.dart';

/// Column definition for [CustomPaginatedTable].
///
/// Supports either a [flex] factor (fills available space proportionally via
/// [Expanded]) or a [fixedWidth] (rendered as a [SizedBox]).  When both are
/// omitted the column defaults to `flex: 1`.
class CustomTableColumn {
  const CustomTableColumn({
    required this.label,
    this.flex,
    this.fixedWidth,
    this.alignment,
    this.headerAlignment,
    this.padding,
  });

  /// Header cell label text.
  final String label;

  /// Proportional flex factor.  Mutually exclusive with [fixedWidth].
  final int? flex;

  /// Fixed pixel width.  Mutually exclusive with [flex].
  final double? fixedWidth;

  /// Alignment used to position the header text widget.
  final Alignment? alignment;

  /// Text alignment of the header label.
  final TextAlign? headerAlignment;

  /// Optional padding applied around the header label.
  final EdgeInsetsGeometry? padding;
}

/// A fully customisable, generic, horizontally-scrollable data table widget
/// with an optional paginated footer.
///
/// The widget composes three layers:
///   1. A **header row** built from [columns].
///   2. A list of **prebuilt row widgets** supplied by the caller.
///   3. An optional **footer** with range label, rows-per-page selector, and
///      [CustomPaginatedNavigationWidget].
///
/// The table always expands to at least [minTableWidth] pixels wide and
/// scrolls horizontally when the parent is narrower.
class CustomPaginatedTable extends StatelessWidget {
  const CustomPaginatedTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.currentPage,
    required this.totalPages,
    this.minTableWidth = 960.0,
    this.onPageChanged,
    this.onPreviousPage,
    this.onNextPage,
    this.rangeLabel,
    this.rowsPerPage,
    this.rowsPerPageOptions,
    this.onRowsPerPageChanged,
    this.emptyState,
    this.headerPadding,
    this.footerPadding,
    this.headerDecoration,
    this.rowDividerColor,
    this.headerStyle,
    this.showFooter = true,
    this.footerSpacing,
  });

  /// Column definitions that drive the header row rendering.
  final List<CustomTableColumn> columns;

  /// Prebuilt row widgets (one per data row).  Callers are responsible for
  /// building these with the correct [Expanded]/[SizedBox] column layout.
  final List<Widget> rows;

  /// 1-based index of the active page.
  final int currentPage;

  /// Total number of pages.
  final int totalPages;

  /// Minimum horizontal width before horizontal scrolling kicks in.
  final double minTableWidth;

  /// Fired when a page number button is pressed.
  final ValueChanged<int>? onPageChanged;

  /// Fired when the Previous chevron is pressed.
  final VoidCallback? onPreviousPage;

  /// Fired when the Next chevron is pressed.
  final VoidCallback? onNextPage;

  /// Descriptive label shown on the left side of the footer
  /// (e.g. "Showing 1–10 of 100 items").
  final String? rangeLabel;

  /// Currently selected rows-per-page value (used by the dropdown).
  final int? rowsPerPage;

  /// Selectable options for the rows-per-page dropdown.
  final List<int>? rowsPerPageOptions;

  /// Fired when the user picks a different rows-per-page value.
  final ValueChanged<int>? onRowsPerPageChanged;

  /// Widget shown in place of rows when [rows] is empty.
  final Widget? emptyState;

  /// Padding applied inside the header container.
  final EdgeInsetsGeometry? headerPadding;

  /// Padding applied around the footer.
  final EdgeInsetsGeometry? footerPadding;

  /// Override the header container decoration (defaults to a bottom border).
  final BoxDecoration? headerDecoration;

  /// Color of the divider between rows.  Not used by the table itself but can
  /// be forwarded to callers for consistency.
  final Color? rowDividerColor;

  /// Text style override for all header label cells.
  final TextStyle? headerStyle;

  /// Whether to render the pagination footer (default: `true`).
  final bool showFooter;

  /// Vertical space between the table body and the footer.
  final double? footerSpacing;

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveDecoration =
        headerDecoration ??
        BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
          ),
        );

    final effectiveHeaderStyle =
        headerStyle ??
        AppTypography.r12.copyWith(
          color: AppColors.textSecondaryLight,
          fontWeight: FontWeight.w500,
        );

    return Container(
      padding:
          headerPadding ?? const EdgeInsets.symmetric(vertical: 12),
      decoration: effectiveDecoration,
      child: Row(
        children: columns.map((col) {
          Widget label = Text(
            col.label,
            textAlign: col.headerAlignment,
            style: effectiveHeaderStyle,
          );

          if (col.padding != null) {
            label = Padding(padding: col.padding!, child: label);
          }

          if (col.alignment != null) {
            label = Align(alignment: col.alignment!, child: label);
          }

          if (col.fixedWidth != null) {
            return SizedBox(width: col.fixedWidth!, child: label);
          }

          return Expanded(flex: col.flex ?? 1, child: label);
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Footer
  // ---------------------------------------------------------------------------

  Widget _buildFooter(BuildContext context) {
    final paginationControls = CustomPaginatedNavigationWidget(
      currentPage: currentPage,
      totalPages: totalPages,
      onPageChanged: onPageChanged,
      onPreviousPage: onPreviousPage,
      onNextPage: onNextPage,
    );

    final hasRowsPerPage =
        rowsPerPage != null &&
        rowsPerPageOptions != null &&
        onRowsPerPageChanged != null;

    final rowsPerPageSelector =
        hasRowsPerPage
            ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rows per page',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(width: 8),
                CustomFilterButton<int>(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  items: rowsPerPageOptions!,
                  value: rowsPerPage,
                  label: '$rowsPerPage',
                  onSelected: onRowsPerPageChanged!,
                ),
              ],
            )
            : null;

    return Padding(
      padding:
          footerPadding ?? const EdgeInsets.only(top: 12),
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          final isCompact = constraints.maxWidth < 600;

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (rangeLabel != null)
                      Expanded(
                        child: Text(
                          rangeLabel!,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    if (rowsPerPageSelector != null) rowsPerPageSelector,
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: paginationControls,
                ),
              ],
            );
          }

          // Wide layout
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (rangeLabel != null)
                    Text(
                      rangeLabel!,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  if (rangeLabel != null && rowsPerPageSelector != null)
                    const SizedBox(width: 16),
                  if (rowsPerPageSelector != null) rowsPerPageSelector,
                ],
              ),
              paginationControls,
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final showFooterWidget =
        showFooter && (currentPage > 0 || totalPages > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontally scrollable table body
        LayoutBuilder(
          builder: (ctx, constraints) {
            final tableWidth = max(constraints.maxWidth, minTableWidth);

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(ctx),
                    if (rows.isEmpty && emptyState != null)
                      emptyState!
                    else
                      ...rows,
                  ],
                ),
              ),
            );
          },
        ),

        // Footer
        if (showFooterWidget) ...[
          SizedBox(height: footerSpacing ?? 0),
          _buildFooter(context),
        ],
      ],
    );
  }
}
