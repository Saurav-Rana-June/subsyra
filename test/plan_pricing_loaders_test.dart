import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/planPricing/plan_pricing.screen.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Plan Pricing Loaders Component Tests', () {
    testWidgets('CustomPlanCardLoader renders individual card and responsive section', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const CustomPlanCardLoader(hasPopularBadge: true),
                  CustomPlanCardLoader.section(isDesktop: true, isTablet: false, count: 3),
                  CustomPlanCardLoader.section(isDesktop: false, isTablet: false, count: 3),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomPlanCardLoader), findsNWidgets(7));
      expect(find.byType(CustomShimmer), findsWidgets);
    });

    testWidgets('CustomPlanComparisonLoader renders comparison matrix skeleton', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomPlanComparisonLoader(isDesktop: true, categoryCount: 3),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomPlanComparisonLoader), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('CustomEnterpriseBannerLoader renders desktop and mobile banners', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomEnterpriseBannerLoader(isDesktop: true),
                CustomEnterpriseBannerLoader(isDesktop: false),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomEnterpriseBannerLoader), findsNWidgets(2));
    });

    testWidgets('CustomFaqLoader renders FAQ question card skeletons', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomFaqLoader(itemCount: 4),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomFaqLoader), findsOneWidget);
    });

    testWidgets('PlanPricingScreen displays skeleton loaders when isLoadingPlans is true', (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<LandingController>(LandingController());
      final controller = Get.put<PlanPricingController>(PlanPricingController());
      controller.isLoadingPlans.value = true;
      controller.apiPlans.clear();

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PlanPricingScreen(),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomPlanCardLoader), findsWidgets);
      expect(find.byType(CustomPlanComparisonLoader), findsOneWidget);
      expect(find.byType(CustomFaqLoader), findsOneWidget);
    });
  });
}
