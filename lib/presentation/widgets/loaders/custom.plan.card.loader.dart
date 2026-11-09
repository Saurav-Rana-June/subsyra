import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for individual Plan & Pricing tier cards and responsive sections
/// ([PlanPricingScreen._buildPlanCardsSection]).
class CustomPlanCardLoader extends StatelessWidget {
  final double? width;
  final bool hasPopularBadge;

  const CustomPlanCardLoader({
    super.key,
    this.width,
    this.hasPopularBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final cardBody = CustomPrimaryCard(
      width: width,
      padding: const EdgeInsets.all(24),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top icon box + status badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomShimmerBox(
                    width: 44,
                    height: 44,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  CustomShimmerBox(
                    width: 80,
                    height: 22,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Plan Name
              CustomShimmerBox(
                width: 120,
                height: 20,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),

              // Trial Badge placeholder
              SizedBox(
                height: 26,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CustomShimmerBox(
                    width: 100,
                    height: 20,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Price & Cadence
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  CustomShimmerBox(
                    width: 110,
                    height: 32,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(width: 6),
                  CustomShimmerBox(
                    width: 48,
                    height: 14,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Annual saving line
              SizedBox(
                height: 18,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CustomShimmerBox(
                    width: 85,
                    height: 13,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Description lines
              CustomShimmerBox(
                width: double.infinity,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              CustomShimmerBox(
                width: 160,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 16),

              // Features Checklist
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Column(
                  children: List.generate(4, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const CustomShimmerBox(
                            width: 14,
                            height: 14,
                            shape: BoxShape.circle,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomShimmerBox(
                              width: double.infinity,
                              height: 13,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),

          // Action Button pinned at bottom
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: CustomShimmerBox(
              width: double.infinity,
              height: 44,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
          ),
        ],
      ),
    );

    if (!hasPopularBadge) {
      return CustomShimmer(child: cardBody);
    }

    return CustomShimmer(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          cardBody,
          Positioned(
            top: -14,
            child: CustomShimmerBox(
              width: 100,
              height: 26,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a responsive grid/row matching `_buildPlanCardsSection`.
  static Widget section({
    required bool isDesktop,
    required bool isTablet,
    int count = 3,
  }) {
    final cards = List.generate(count, (index) {
      return CustomPlanCardLoader(
        hasPopularBadge: index == 1, // Growth / Popular middle card
      );
    });

    if (isDesktop || isTablet) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: cards.map((c) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: c,
              ),
            );
          }).toList(),
        ),
      );
    }

    return Column(
      children: cards.map((c) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: c,
        );
      }).toList(),
    );
  }
}

