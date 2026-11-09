import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for Frequently Asked Questions accordion sections
/// ([PlanPricingScreen._buildFaqSection] & [CustomFaqSection]).
class CustomFaqLoader extends StatelessWidget {
  final int itemCount;
  final bool showHeader;

  const CustomFaqLoader({
    super.key,
    this.itemCount = 4,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final questionWidths = [260.0, 210.0, 290.0, 240.0];

    return CustomShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader) ...[
            Center(
              child: CustomShimmerBox(
                width: 280,
                height: 26,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // FAQ item skeletons
          ...List.generate(itemCount, (index) {
            final qWidth = questionWidths[index % questionWidths.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(color: theme.colorScheme.outline),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CustomShimmerBox(
                          width: qWidth,
                          height: 14,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const CustomShimmerBox(
                      width: 16,
                      height: 16,
                      shape: BoxShape.circle,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

