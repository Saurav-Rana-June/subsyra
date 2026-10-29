import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/customers/customers.screen.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/landing/landing.screen.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/subscriptions/subscriptions.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late LandingController landingController;

  setUp(() {
    Get.reset();
    landingController = Get.put<LandingController>(LandingController());
    Get.put<DashboardController>(DashboardController());
    Get.put<SubscriptionsController>(SubscriptionsController());
    Get.put<CustomersController>(CustomersController());
  });

  tearDown(() {
    Get.reset();
  });

  group('LandingScreen Shell Widget Tests', () {
    testWidgets('Renders persistent App Shell (Topbar, Sidebar, and Dashboard content) on desktop',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: LandingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Topbar elements
      expect(find.text('Search...'), findsOneWidget);

      // Title in topbar + item in sidebar
      expect(find.text('Dashboard'), findsNWidgets(2));

      // Sidebar navigation items
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Plans'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Default changeable content is Dashboard
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Monthly Recurring Revenue'), findsOneWidget);
      expect(find.text('Subscription summary'), findsOneWidget);
    });

    testWidgets('Dynamically switches changeable content slot and updates topbar title on navigation',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: LandingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Navigate to Subscriptions
      landingController.onNavigate(Routes.subscriptions);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Subscriptions');
      expect(find.byType(SubscriptionsScreen), findsOneWidget);
      expect(find.text('Enterprise Plan'), findsOneWidget);

      // 2. Navigate to Customers
      landingController.onNavigate(Routes.customers);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Customers');
      expect(find.byType(CustomersScreen), findsOneWidget);
      expect(find.text('Search name, email or mobile'), findsOneWidget);

      // 3. Navigate to Invoices
      landingController.onNavigate(Routes.invoices);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Invoices');
      expect(find.text('Track issued invoices, tax breakdown receipts, overdue notices, and automated reminders.'),
          findsOneWidget);

      // 4. Navigate to Payments
      landingController.onNavigate(Routes.payments);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Payments');
      expect(find.text('Audit payment gateway transactions, settlements, chargebacks, and refund records.'),
          findsOneWidget);

      // 5. Navigate to Analytics
      landingController.onNavigate(Routes.analytics);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Analytics');
      expect(find.text('Monitor MRR / ARR growth, cohort retention curves, churn analytics, and forecasts.'),
          findsOneWidget);

      // 6. Navigate to Settings
      landingController.onNavigate(Routes.settings);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Settings');
      expect(find.text('Configure billing preferences, payment gateways, tax rules, webhooks, and team access.'),
          findsOneWidget);

      // 7. Navigate back to Dashboard
      landingController.onNavigate(Routes.dashboard);
      await tester.pumpAndSettle();

      expect(landingController.currentTitle, 'Dashboard');
      expect(find.text('Overview'), findsOneWidget);
    });

    testWidgets('Opens mobile drawer navigation on small screens', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: LandingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // In mobile, drawer hamburger icon is present
      final menuButton = find.byIcon(Icons.menu);
      expect(menuButton, findsOneWidget);

      // Tap hamburger to open drawer
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // Drawer should now be open with sidebar navigation
      expect(find.byType(Drawer), findsOneWidget);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
    });
  });
}
