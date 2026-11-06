import 'package:flutter/material.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for the Customer Summary Hero component
/// ([DashboardScreen._buildCustomerSummaryHero]).
class CustomCustomerHeroLoader extends StatelessWidget {
  final bool isDesktop;

  const CustomCustomerHeroLoader({
    super.key,
    this.isDesktop = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: CustomPrimaryCard(
        width: double.infinity,
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 20,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              // Left: Icon + Plan Name, Status Badge, Subtitle
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomShimmerBox(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomShimmerBox(
                            width: 130,
                            height: 20,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(width: 10),
                          CustomShimmerBox(
                            width: 60,
                            height: 20,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CustomShimmerBox(
                        width: 220,
                        height: 13,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ],
              ),

              // Right: Action buttons
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  CustomShimmerBox(
                    width: 120,
                    height: 42,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  CustomShimmerBox(
                    width: 120,
                    height: 42,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
