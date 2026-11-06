import 'package:flutter/material.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for the Subscription Summary table component
/// ([DashboardScreen._SubscriptionSummaryCard]).
class CustomSubscriptionSummaryLoader extends StatelessWidget {
  final bool isDesktop;
  final int rowCount;

  const CustomSubscriptionSummaryLoader({
    super.key,
    this.isDesktop = true,
    this.rowCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: CustomPrimaryCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            if (isDesktop)
              _buildTableContent(context)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 440, child: _buildTableContent(context)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomShimmerBox(
          width: 170,
          height: 20,
          borderRadius: BorderRadius.circular(6),
        ),
        const SizedBox(width: 12),
        CustomShimmerBox(
          width: 80,
          height: 36,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  Widget _buildTableContent(BuildContext context) {
    return Column(
      children: [
        _buildTableHeader(context),
        ...List.generate(rowCount, (index) => _buildTableRow(context, index)),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 7,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomShimmerBox(width: 60, height: 12),
            ),
          ),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(width: 80, height: 12),
            ),
          ),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: CustomShimmerBox(width: 44, height: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, int index) {
    // Varied widths for realistic customer names
    final customerWidths = [120.0, 95.0, 110.0, 130.0, 100.0];
    final customerWidth = customerWidths[index % customerWidths.length];

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomShimmerBox(
                width: customerWidth,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(
                width: 72,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: CustomShimmerBox(
                width: 62,
                height: 22,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
