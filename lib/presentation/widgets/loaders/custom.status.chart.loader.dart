import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for the Subscription Status Chart component
/// ([DashboardScreen._SubscriptionStatusChartCard]).
class CustomStatusChartLoader extends StatelessWidget {
  final double chartHeight;
  final int barCount;

  const CustomStatusChartLoader({
    super.key,
    this.chartHeight = 288.0,
    this.barCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: CustomPrimaryCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildChartSkeleton(context),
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
          width: 150,
          height: 20,
          borderRadius: BorderRadius.circular(6),
        ),
        const SizedBox(width: 12),
        CustomShimmerBox(
          width: 75,
          height: 36,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  Widget _buildChartSkeleton(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkProgressTrack
        : AppColors.lightProgressTrack;

    // Simulated height factors for bars
    final heightFactors = [0.70, 0.35, 0.20, 0.12];

    return SizedBox(
      height: chartHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Y-Axis skeleton labels
          SizedBox(
            width: 28,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                6,
                (index) => const CustomShimmerBox(
                  width: 20,
                  height: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Bars Area
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(barCount, (index) {
                final factor = heightFactors[index % heightFactors.length];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      children: [
                        // Bar track + fill
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: trackColor,
                              borderRadius: BorderRadius.circular(AppRadius.card - 2),
                            ),
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: factor,
                              widthFactor: 1.0,
                              child: CustomShimmerBox(
                                borderRadius: BorderRadius.circular(AppRadius.card - 2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Percentage label skeleton
                        const CustomShimmerBox(
                          width: 32,
                          height: 12,
                        ),
                        const SizedBox(height: 6),

                        // Category label skeleton
                        const CustomShimmerBox(
                          width: 44,
                          height: 12,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

