import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for the Plans & Pricing Feature Comparison Matrix
/// ([PlanPricingScreen._buildComparisonSection]).
class CustomPlanComparisonLoader extends StatelessWidget {
  final bool isDesktop;
  final int categoryCount;

  const CustomPlanComparisonLoader({
    super.key,
    this.isDesktop = true,
    this.categoryCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Header
          Center(
            child: Column(
              children: [
                CustomShimmerBox(
                  width: 170,
                  height: 26,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 8),
                CustomShimmerBox(
                  width: 320,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Comparison Table Container
          CustomPrimaryCard(
            backgroundColor: theme.colorScheme.surface,
            borderColor: theme.colorScheme.outline,
            borderRadius: BorderRadius.circular(AppRadius.card),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tableWidth = constraints.maxWidth > 720.0
                    ? constraints.maxWidth
                    : 720.0;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        // Header Row
                        _buildHeaderRow(context),

                        // Simulated Category Groups
                        ...List.generate(
                          categoryCount,
                          (idx) => _buildCategoryGroup(context, idx),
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

  Widget _buildHeaderRow(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 22,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomShimmerBox(width: 80, height: 14),
            ),
          ),
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(width: 55, height: 14),
            ),
          ),
          Expanded(
            flex: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomShimmerBox(width: 55, height: 14),
                SizedBox(width: 8),
                CustomShimmerBox(width: 44, height: 16),
              ],
            ),
          ),
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(width: 65, height: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGroup(BuildContext context, int groupIndex) {
    final groupTitles = [
      'Core Billing & Usage',
      'Integrations & Payments',
      'Security & Governance',
    ];
    final title = groupTitles[groupIndex % groupTitles.length];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Category Header bar
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomShimmerBox(
                  width: title.length * 7.5,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
                const CustomShimmerBox(
                  width: 14,
                  height: 14,
                  borderRadius: BorderRadius.all(Radius.circular(3)),
                ),
              ],
            ),
          ),
        ),

        // Simulated Item rows
        ...List.generate(3, (i) => _buildItemRow(context, i)),
      ],
    );
  }

  Widget _buildItemRow(BuildContext context, int index) {
    final widths = [140.0, 110.0, 160.0];
    final width = widths[index % widths.length];

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.lightBorderSubtle),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: CustomShimmerBox(
                  width: width,
                  height: 13,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(
                width: 22,
                height: 14,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
          const Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(
                width: 22,
                height: 14,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
          const Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.center,
              child: CustomShimmerBox(
                width: 38,
                height: 14,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

