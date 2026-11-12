import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/planPricing/plan_pricing.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late PlanPricingController controller;

  setUp(() {
    Get.reset();
    Get.put<LandingController>(LandingController());
    controller = Get.put<PlanPricingController>(PlanPricingController());
  });

  tearDown(() {
    Get.reset();
  });

  group('PlanPricingScreen Widget Tests', () {
    testWidgets('Renders header, cadence switcher, 3 tier cards, matrix, banner, and FAQs on desktop',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PlanPricingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Flexible pricing tag and main title
      expect(find.text('Flexible Pricing'), findsOneWidget);
      expect(find.text('Simple, transparent pricing for growing businesses'), findsOneWidget);
      expect(find.text('Choose the plan that fits your stage. Switch or cancel anytime.'), findsOneWidget);

      // Cadence switcher
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Save 17% on Annual Billing'), findsOneWidget);

      // 3 Plans
      expect(find.text('Starter'), findsNWidgets(2)); // Card + Comparison header
      expect(find.text('Growth'), findsNWidgets(2)); // Card + Comparison header
      expect(find.text('Enterprise'), findsNWidgets(2)); // Card + Comparison header
      expect(find.text('Most Popular'), findsOneWidget);

      // Pricing amounts in monthly mode
      expect(find.text('₹499'), findsOneWidget);
      expect(find.text('₹1,499'), findsOneWidget);
      expect(find.text('₹4,999'), findsOneWidget);

      // Compare plans section
      expect(find.text('Compare plans'), findsOneWidget);
      expect(find.text('Core Limits'), findsOneWidget);
      expect(find.text('Automation & Dunning'), findsOneWidget);
      expect(find.text('Analytics & Reporting'), findsOneWidget);
      expect(find.text('Support & SLAs'), findsOneWidget);
      expect(find.text('Security & Compliance'), findsOneWidget);

      // Enterprise Banner
      expect(find.text('Need a custom contract or high volume?'), findsOneWidget);
      expect(find.text('Talk to an Expert'), findsOneWidget);
      expect(find.text('Calculate ROI'), findsOneWidget);

      // FAQs
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(find.text('How does the free trial work?'), findsOneWidget);
      expect(find.text('What happens when I upgrade mid-cycle?'), findsOneWidget);
    });

    testWidgets('Toggles billing cadence from monthly to annual and updates pricing and savings',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PlanPricingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Yearly'
      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();

      expect(controller.isMonthly, isFalse);
      expect(find.text('₹4,990'), findsOneWidget);
      expect(find.text('₹14,990'), findsOneWidget);
      expect(find.text('₹49,990'), findsOneWidget);
      expect(find.text('Save ₹998 a year vs monthly'), findsOneWidget);
      expect(find.text('Save ₹2,998 a year vs monthly'), findsOneWidget);
      expect(find.text('Save ₹9,998 a year vs monthly'), findsOneWidget);
    });

    testWidgets('Resolves active subscription plan and opens plan upgrade modal without Preview as bar',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      controller.activeSubscription.value = const SubscriptionDto(
        id: 1,
        userId: 1,
        planId: 2,
        status: 'ACTIVE',
        priceAmount: 149900,
        billingInterval: 'MONTHLY',
        plan: PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'MONTHLY',
        ),
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PlanPricingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Preview as switcher should not be present
      expect(find.text('Preview as'), findsNothing);

      // In active Growth plan, starter has Downgrade Plan, Growth has Current Plan, Enterprise has Upgrade Plan
      expect(find.text('Current Active Plan'), findsOneWidget);
      expect(find.text('Current Plan'), findsOneWidget);
      expect(find.text('Downgrade Plan'), findsOneWidget);
      expect(find.text('Upgrade Plan'), findsOneWidget);

      // Tap Upgrade Plan for Enterprise
      await tester.tap(find.text('Upgrade Plan'));
      await tester.pumpAndSettle();

      // Modal appears
      expect(find.text('Upgrade to Enterprise'), findsOneWidget);
      expect(find.text('Review the prorated charge for the rest of this billing period.'), findsOneWidget);
      expect(find.text('Pay today'), findsOneWidget);
      expect(find.text('Pay & Upgrade Now'), findsOneWidget);

      // Confirm Upgrade
      await tester.tap(find.text('Pay & Upgrade Now'));
      await tester.pumpAndSettle();

      // Modal closed, notification handled via CustomSnackbar (no inline banner)
      expect(find.text('Upgrade to Enterprise'), findsNothing);
      expect(controller.notice.value?.title, equals('You are now on Enterprise'));
      expect(find.text('You are now on Enterprise'), findsNothing);
      expect(controller.curIdx, equals(2));
    });

    testWidgets('Does not overflow Current Active Plan badge when viewport shrinks across tablet and mobile',
        (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      controller.activeSubscription.value = const SubscriptionDto(
        id: 1,
        userId: 1,
        planId: 2,
        status: 'ACTIVE',
        priceAmount: 149900,
        billingInterval: 'MONTHLY',
        plan: PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'MONTHLY',
        ),
      );

      for (final size in const [
        Size(680, 1200),
        Size(800, 1200),
        Size(360, 800),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          const GetMaterialApp(
            home: PlanPricingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Preview as'), findsNothing);
        expect(find.text('Current Active Plan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Toggles comparison categories and FAQ accordions',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PlanPricingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Toggle Core Limits category collapse
      final scrollableFinder = find.byType(Scrollable).first;
      final coreLimitsFinder = find.text('Core Limits');
      await tester.scrollUntilVisible(coreLimitsFinder, 500, scrollable: scrollableFinder);
      await tester.pumpAndSettle();

      expect(find.text('Active subscriptions'), findsOneWidget);
      await tester.tap(coreLimitsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Active subscriptions'), findsNothing);

      // Scroll down to FAQs
      final faqFinder = find.text('What happens when I upgrade mid-cycle?');
      await tester.scrollUntilVisible(faqFinder, 500, scrollable: scrollableFinder);
      await tester.pumpAndSettle();

      // Tap question 2 to expand
      await tester.tap(faqFinder);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'You get credit for the unused days on your current plan, and you pay the prorated price of the new plan for the rest of the period. The upgrade takes effect immediately.',
        ),
        findsOneWidget,
      );
    });
  });
}
