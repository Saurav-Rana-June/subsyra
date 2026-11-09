import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';
import 'package:subsyra/presentation/widgets/loaders/custom.shimmer.dart';

/// Skeleton loader for the Enterprise Solutions banner
/// ([PlanPricingScreen._buildEnterpriseBanner]).
class CustomEnterpriseBannerLoader extends StatelessWidget {
  final bool isDesktop;

  const CustomEnterpriseBannerLoader({
    super.key,
    this.isDesktop = true,
  });

  @override
  Widget build(BuildContext context) {
    final actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        CustomShimmerBox(
          width: 140,
          height: 48,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        CustomShimmerBox(
          width: 130,
          height: 48,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
      ],
    );

    return CustomShimmer(
      child: CustomPrimaryCard(
        padding: EdgeInsets.all(isDesktop ? 32 : 24),
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: isDesktop
            ? Row(
                children: [
                  CustomShimmerBox(
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomShimmerBox(
                          width: 320,
                          height: 22,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        const SizedBox(height: 8),
                        CustomShimmerBox(
                          width: double.infinity,
                          height: 14,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  actions,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomShimmerBox(
                        width: 48,
                        height: 48,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: CustomShimmerBox(
                          width: 220,
                          height: 18,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomShimmerBox(
                    width: double.infinity,
                    height: 14,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 20),
                  actions,
                ],
              ),
      ),
    );
  }
}

