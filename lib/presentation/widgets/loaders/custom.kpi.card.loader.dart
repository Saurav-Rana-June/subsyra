import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for individual KPI metric cards ([DashboardScreen._buildKpiCard])
/// and full KPI grid/row sections ([DashboardScreen._buildKpiSection]).
class CustomKpiCardLoader extends StatelessWidget {
  final double? width;
  final EdgeInsetsGeometry? padding;

  const CustomKpiCardLoader({
    super.key,
    this.width,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: CustomPrimaryCard(
        width: width,
        padding: padding ?? const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: Icon box + Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomShimmerBox(
                  width: 40,
                  height: 40,
                  borderRadius: BorderRadius.circular(AppRadius.input - 2),
                ),
                CustomShimmerBox(
                  width: 52,
                  height: 22,
                  borderRadius: BorderRadius.circular(12),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Title
            CustomShimmerBox(
              width: 120,
              height: 14,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),

            // Value
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                CustomShimmerBox(
                  width: 100,
                  height: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(width: 8),
                CustomShimmerBox(
                  width: 44,
                  height: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a responsive skeleton row/column matching `_buildKpiSection`.
  static Widget section({required bool isDesktop, int count = 4}) {
    final cards = List.generate(
      count,
      (index) => const CustomKpiCardLoader(),
    );

    if (isDesktop) {
      return Row(
        children: [
          for (int i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 540;
        if (isTablet) {
          final firstRow = cards.take(2).toList();
          final secondRow = cards.skip(2).toList();
          return Column(
            children: [
              Row(
                children: [
                  for (int i = 0; i < firstRow.length; i++) ...[
                    if (i > 0) const SizedBox(width: 16),
                    Expanded(child: firstRow[i]),
                  ],
                ],
              ),
              if (secondRow.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (int i = 0; i < secondRow.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(child: secondRow[i]),
                    ],
                  ],
                ),
              ],
            ],
          );
        }

        return Column(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              cards[i],
            ],
          ],
        );
      },
    );
  }
}

