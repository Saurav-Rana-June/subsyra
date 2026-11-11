import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// A global, reusable skeleton loader widget for paginated tables and list screens.
///
/// Designed for reuse across Subscriptions, Customers, Invoices, Payments, and
/// embedded list cards. Wraps all placeholders in a single synchronized [CustomShimmer]
/// sweep and adapts cleanly across mobile, tablet, and desktop viewports.
class CustomListLoaderWidget extends StatelessWidget {
  const CustomListLoaderWidget({
    super.key,
    this.rowCount = 6,
    this.columnFlexes = const [15, 13, 10, 15, 12, 11, 16],
    this.showHeroSkeleton = false,
    this.showFilterBar = true,
    this.filterTabCount = 5,
    this.showCardHeader = false,
    this.showTableHeader = true,
    this.showFooter = true,
    this.showLeadingAvatar = false,
    this.subtitleColumnIndices = const {0, 2},
    this.badgeColumnIndex,
    this.actionColumnIndex,
    this.minTableWidth = 840.0,
    this.rowHeight = 62.0,
    this.cardPadding = const EdgeInsets.fromLTRB(16, 12, 16, 14),
  });

  /// Preset tailored for full management table screens (Subscriptions, Invoices, Customers, Payments).
  const CustomListLoaderWidget.table({
    super.key,
    this.rowCount = 6,
    this.columnFlexes = const [15, 13, 10, 15, 12, 11, 16],
    this.showHeroSkeleton = false,
    this.showFilterBar = true,
    this.filterTabCount = 6,
    this.showLeadingAvatar = false,
    this.subtitleColumnIndices = const {0, 2},
    this.badgeColumnIndex = 4,
    this.actionColumnIndex = 6,
    this.minTableWidth = 900.0,
    this.rowHeight = 64.0,
  }) : showCardHeader = false,
       showTableHeader = true,
       showFooter = true,
       cardPadding = const EdgeInsets.fromLTRB(16, 12, 16, 14);

  /// Compact preset for embedded cards or detail drawers without filter bars or pagination.
  const CustomListLoaderWidget.compact({
    super.key,
    this.rowCount = 4,
    this.columnFlexes = const [14, 10, 10, 10],
    this.showCardHeader = true,
    this.showTableHeader = true,
    this.showLeadingAvatar = false,
    this.subtitleColumnIndices = const {},
    this.badgeColumnIndex = 3,
    this.actionColumnIndex,
    this.minTableWidth = 520.0,
    this.rowHeight = 52.0,
  }) : showHeroSkeleton = false,
       showFilterBar = false,
       filterTabCount = 0,
       showFooter = false,
       cardPadding = const EdgeInsets.fromLTRB(16, 16, 16, 10);

  /// Number of skeleton rows to render.
  final int rowCount;

  /// Flex weights controlling column widths across the header and rows.
  final List<int> columnFlexes;

  /// Whether to render a hero summary card skeleton above the filter bar.
  final bool showHeroSkeleton;

  /// Whether to render status filter tabs and a search field above the table.
  final bool showFilterBar;

  /// Number of filter pill placeholders in the filter bar.
  final int filterTabCount;

  /// Whether to render a title + action placeholder header inside the card.
  final bool showCardHeader;

  /// Whether to render the table column header row.
  final bool showTableHeader;

  /// Whether to render the pagination footer below the rows.
  final bool showFooter;

  /// Whether the first column includes a circular avatar/icon placeholder.
  final bool showLeadingAvatar;

  /// Column indices that display two stacked lines (primary + secondary).
  final Set<int> subtitleColumnIndices;

  /// Optional column index rendered as a pill status badge placeholder.
  final int? badgeColumnIndex;

  /// Optional column index rendered right-aligned as action button placeholders.
  final int? actionColumnIndex;

  /// Minimum horizontal width before horizontal scrolling engages.
  final double minTableWidth;

  /// Height of each skeleton data row.
  final double rowHeight;

  /// Inner padding of the main table card.
  final EdgeInsetsGeometry cardPadding;

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeroSkeleton) ...[
            _buildHeroSkeleton(context),
            const SizedBox(height: 24),
          ],
          if (showFilterBar) ...[
            _buildFilterBarSkeleton(context),
            const SizedBox(height: 16),
          ],
          CustomPrimaryCard(
            padding: cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showCardHeader) ...[
                  _buildCardHeader(),
                  const SizedBox(height: 12),
                ],
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useScroll = constraints.maxWidth < minTableWidth;
                    final content = SizedBox(
                      width: useScroll ? minTableWidth : constraints.maxWidth,
                      child: Column(
                        children: [
                          if (showTableHeader) _buildTableHeader(context),
                          ...List.generate(
                            rowCount,
                            (i) => _buildTableRow(context, i),
                          ),
                        ],
                      ),
                    );
                    return useScroll
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: content,
                          )
                        : content;
                  },
                ),
                if (showFooter) ...[
                  const SizedBox(height: 12),
                  _buildFooterSkeleton(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSkeleton(BuildContext context) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomShimmerBox(
                width: 48,
                height: 48,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomShimmerBox(
                          width: 160,
                          height: 22,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        const SizedBox(width: 12),
                        CustomShimmerBox(
                          width: 64,
                          height: 24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    CustomShimmerBox(
                      width: 240,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
              CustomShimmerBox(
                width: 110,
                height: 30,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
          const SizedBox(height: 24),
          CustomShimmerBox(
            width: double.infinity,
            height: 10,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomShimmerBox(
                width: 130,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
              CustomShimmerBox(
                width: 150,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CustomShimmerBox(
                width: 128,
                height: 44,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              const SizedBox(width: 12),
              CustomShimmerBox(
                width: 132,
                height: 44,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBarSkeleton(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 720;
        final pills = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(filterTabCount, (index) {
            final widths = [64.0, 84.0, 88.0, 92.0, 78.0, 118.0];
            return CustomShimmerBox(
              width: widths[index % widths.length],
              height: 38,
              borderRadius: BorderRadius.circular(20),
            );
          }),
        );

        final searchBox = CustomShimmerBox(
          width: isCompact ? double.infinity : 280,
          height: 44,
          borderRadius: BorderRadius.circular(AppRadius.input),
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [pills, const SizedBox(height: 12), searchBox],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: pills),
            const SizedBox(width: 16),
            searchBox,
          ],
        );
      },
    );
  }

  Widget _buildCardHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomShimmerBox(
          width: 160,
          height: 20,
          borderRadius: BorderRadius.circular(6),
        ),
        CustomShimmerBox(
          width: 96,
          height: 36,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        children: List.generate(columnFlexes.length, (colIndex) {
          final isRightAligned = colIndex == actionColumnIndex;
          return Expanded(
            flex: columnFlexes[colIndex],
            child: Align(
              alignment: isRightAligned
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: CustomShimmerBox(
                width: isRightAligned ? 54 : 74,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, int rowIndex) {
    final theme = Theme.of(context);
    final primaryWidths = [110.0, 92.0, 124.0, 102.0, 116.0, 88.0];
    final primaryWidth = primaryWidths[rowIndex % primaryWidths.length];

    return Container(
      height: rowHeight,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: List.generate(columnFlexes.length, (colIndex) {
          return Expanded(
            flex: columnFlexes[colIndex],
            child: _buildCell(colIndex, primaryWidth),
          );
        }),
      ),
    );
  }

  Widget _buildCell(int colIndex, double primaryWidth) {
    if (colIndex == actionColumnIndex) {
      return LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 116) {
            return Align(
              alignment: Alignment.centerRight,
              child: CustomShimmerBox(
                width: 28,
                height: 28,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomShimmerBox(
                width: 78,
                height: 34,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 6),
              CustomShimmerBox(
                width: 28,
                height: 28,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          );
        },
      );
    }

    if (colIndex == badgeColumnIndex) {
      return Align(
        alignment: Alignment.centerLeft,
        child: CustomShimmerBox(
          width: 72,
          height: 24,
          borderRadius: BorderRadius.circular(12),
        ),
      );
    }

    final hasSubtitle = subtitleColumnIndices.contains(colIndex);
    final textBlock = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomShimmerBox(
          width: colIndex == 0 ? primaryWidth : 88,
          height: 14,
          borderRadius: BorderRadius.circular(4),
        ),
        if (hasSubtitle) ...[
          const SizedBox(height: 6),
          CustomShimmerBox(
            width: colIndex == 0 ? 70 : 64,
            height: 11,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ],
    );

    if (colIndex == 0 && showLeadingAvatar) {
      return Row(
        children: [
          const CustomShimmerBox(
            width: 34,
            height: 34,
            shape: BoxShape.circle,
          ),
          const SizedBox(width: 10),
          Flexible(child: textBlock),
        ],
      );
    }

    return textBlock;
  }

  Widget _buildFooterSkeleton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomShimmerBox(
          width: 160,
          height: 14,
          borderRadius: BorderRadius.circular(4),
        ),
        Row(
          children: List.generate(
            4,
            (i) => Padding(
              padding: const EdgeInsets.only(left: 6),
              child: CustomShimmerBox(
                width: 34,
                height: 34,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

