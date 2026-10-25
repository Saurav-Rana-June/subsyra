import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/subscriptions/subscriptions.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late SubscriptionsController controller;

  setUp(() {
    Get.reset();
    controller = Get.put<SubscriptionsController>(SubscriptionsController());
  });

  tearDown(() {
    Get.reset();
  });

  Widget buildTestApp() {
    return GetMaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: SubscriptionsScreen(),
      ),
    );
  }

  group('SubscriptionsScreen Widget Tests', () {
    testWidgets('Renders all primary sections matching design template', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // 1. Dunning banner
      expect(find.text(SubscriptionsController.dunningTitle), findsOneWidget);
      expect(find.text(SubscriptionsController.dunningDescription), findsOneWidget);
      expect(find.text('Pay Now'), findsNWidgets(2)); // in dunning banner & table row

      // 2. Downgrade banner
      expect(find.text(SubscriptionsController.downgradeTitle), findsOneWidget);
      expect(find.text(SubscriptionsController.downgradeDescription), findsOneWidget);
      expect(find.text('Keep Current Plan'), findsOneWidget);

      // 3. Hero Card
      expect(find.text('Enterprise Plan'), findsOneWidget);
      expect(find.text('₹4,999'), findsOneWidget);
      expect(find.text(' / month'), findsOneWidget);
      expect(find.text('Billing period'), findsOneWidget);
      expect(find.text('15 days elapsed · 16 days remaining'), findsOneWidget);
      expect(find.text('Change Plan'), findsOneWidget);
      expect(find.text('View Invoices'), findsOneWidget);
      expect(find.text('Cancel Subscription'), findsOneWidget);

      // 4. Filter tabs with initial counts
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Active'), findsWidgets);
      expect(find.text('Trialing'), findsWidgets);
      expect(find.text('Past Due'), findsWidgets);
      expect(find.text('Pending Payment'), findsWidgets);
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('Expired'), findsWidgets);

      // 5. Search field
      expect(find.text('Search plan, customer or ID'), findsOneWidget);

      // 6. Data table rows
      expect(find.text('Northwind Labs'), findsOneWidget);
      expect(find.text('#SUB-1042'), findsWidgets);
      expect(find.text('Acme Studio'), findsOneWidget);
      expect(find.text('Orbit Health'), findsOneWidget);
      expect(find.text('Brightloop Co.'), findsOneWidget);
      expect(find.text('Pinecrest Retail'), findsOneWidget);
      expect(find.text('Lumen Media'), findsOneWidget);
      expect(find.text('Vantage Cloud'), findsOneWidget);
      expect(find.text('Kestrel Analytics'), findsOneWidget);

      // 7. Footer
      expect(find.text('Showing 8 of 8 subscriptions'), findsOneWidget);
    });

    testWidgets('Status tab filter filters table rows dynamically', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Filter by Trialing
      final trialingTab = find.widgetWithText(InkWell, 'Trialing');
      expect(trialingTab, findsOneWidget);
      await tester.tap(trialingTab);
      await tester.pumpAndSettle();

      expect(controller.selectedFilter.value, 'Trialing');
      expect(controller.filteredSubscriptions.length, 1);
      expect(find.text('Brightloop Co.'), findsOneWidget);
      expect(find.text('Northwind Labs'), findsNothing);
      expect(find.text('Showing 1 of 8 subscriptions'), findsOneWidget);

      // Filter by All to reset
      final allTab = find.widgetWithText(InkWell, 'All');
      await tester.tap(allTab);
      await tester.pumpAndSettle();

      expect(controller.selectedFilter.value, 'All');
      expect(controller.filteredSubscriptions.length, 8);
      expect(find.text('Showing 8 of 8 subscriptions'), findsOneWidget);
    });

    testWidgets('Search input filters table rows by customer, plan or ID', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Search for Orbit
      final searchInput = find.byType(TextField);
      expect(searchInput, findsOneWidget);
      await tester.enterText(searchInput, 'Orbit');
      await tester.pumpAndSettle();

      expect(controller.filteredSubscriptions.length, 1);
      expect(find.text('Orbit Health'), findsOneWidget);
      expect(find.text('Northwind Labs'), findsNothing);
      expect(find.text('Showing 1 of 8 subscriptions'), findsOneWidget);

      // Empty query shows empty state when nothing matches
      await tester.enterText(searchInput, 'NonExistentPlan');
      await tester.pumpAndSettle();

      expect(controller.filteredSubscriptions.length, 0);
      expect(find.text('No subscriptions match your filters.'), findsOneWidget);
      expect(find.text('Showing 0 of 8 subscriptions'), findsOneWidget);
    });

    testWidgets('Action buttons trigger controller callbacks without exception', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap Pay Now banner button
      final payNowBanner = find.widgetWithText(ElevatedButton, 'Pay Now');
      await tester.tap(payNowBanner);
      await tester.pump(const Duration(seconds: 4));

      // Tap Keep Current Plan
      final keepCurrentPlan = find.text('Keep Current Plan');
      await tester.tap(keepCurrentPlan);
      await tester.pump(const Duration(seconds: 4));

      // Tap Change Plan
      final changePlan = find.text('Change Plan');
      await tester.tap(changePlan);
      await tester.pump(const Duration(seconds: 4));

      // Tap View Invoices
      final viewInvoices = find.text('View Invoices');
      await tester.tap(viewInvoices);
      await tester.pump(const Duration(seconds: 4));

      // Tap Cancel Subscription
      final cancelSubscription = find.text('Cancel Subscription');
      await tester.tap(cancelSubscription);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
