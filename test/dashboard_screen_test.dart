import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    Get.reset();
    Get.put<DashboardController>(DashboardController());
  });

  tearDown(() {
    Get.reset();
  });

  group('DashboardScreen Widget Tests', () {
    testWidgets('Renders all desktop dashboard elements matching HTML specification', (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Overview Header
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Last 30 Days'), findsOneWidget);

      // 4 KPI Cards
      expect(find.text('Monthly Recurring Revenue'), findsOneWidget);
      expect(find.text(DashboardController.kpiMetrics[0].mainValue), findsOneWidget);
      expect(find.text('↗ 12%'), findsOneWidget);

      expect(find.text('Active Subscriptions'), findsOneWidget);
      expect(find.text('1,240'), findsOneWidget);
      expect(find.text(' / 1,500'), findsOneWidget);
      expect(find.text('↗ 9%'), findsOneWidget);

      expect(find.text('Churn Rate'), findsOneWidget);
      expect(find.text('2.4'), findsOneWidget);
      expect(find.text(' %'), findsOneWidget);
      expect(find.text('↗ 5%'), findsOneWidget);

      expect(find.text('Overdue Invoices'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text(' / 240'), findsOneWidget);
      expect(find.text('↘ 15%'), findsOneWidget);

      // Subscription summary card
      expect(find.text('Subscription summary'), findsOneWidget);
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Renewal Date'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Northwind Labs'), findsOneWidget);
      expect(find.text('Acme Studio'), findsOneWidget);

      // Subscription Status chart card
      expect(find.text('Subscription Status'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('80'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('14%'), findsOneWidget);
      expect(find.text('8%'), findsOneWidget);
      expect(find.text('6%'), findsOneWidget);
    });

    testWidgets('Renders mobile layout without overflowing', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Monthly Recurring Revenue'), findsOneWidget);
    });

    testWidgets('Opens filter dropdown and updates selected period value', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<DashboardController>();
      expect(controller.selectedPeriod.value, 'Last 30 Days');

      // Tap period filter button
      await tester.tap(find.text('Last 30 Days'));
      await tester.pumpAndSettle();

      // Tap on 'Last 7 Days' from the dropdown menu
      await tester.tap(find.text('Last 7 Days'));
      await tester.pumpAndSettle();

      expect(controller.selectedPeriod.value, 'Last 7 Days');
      expect(find.text('Last 7 Days'), findsOneWidget);
    });
  });
}
