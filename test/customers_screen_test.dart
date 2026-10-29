import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/customers/customers.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late CustomersController controller;

  setUp(() {
    Get.reset();
    controller = Get.put<CustomersController>(CustomersController());
  });

  tearDown(() {
    Get.reset();
  });

  group('CustomersScreen & Controller Widget Tests', () {
    testWidgets('Renders all KPI cards and Customer Directory components',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 4 KPI Cards
      expect(find.text('Total Customers'), findsOneWidget);
      expect(find.text('1,482'), findsOneWidget);
      expect(find.text('↗ 8%'), findsOneWidget);

      expect(find.text('Active Subscribers'), findsOneWidget);
      expect(find.text('1,240'), findsOneWidget);
      expect(find.text(' / 84% of total'), findsOneWidget);
      expect(find.text('↗ 9%'), findsOneWidget);

      expect(find.text('Avg. Revenue Per User'), findsOneWidget);
      expect(find.text('₹ 1,684'), findsOneWidget);
      expect(find.text('↗ 4%'), findsOneWidget);

      expect(find.text('Churned / Inactive'), findsOneWidget);
      expect(find.text('242'), findsOneWidget);
      expect(find.text('16% churn'), findsOneWidget);

      // Directory Controls
      expect(find.text('Search name, email or mobile'), findsOneWidget);

      // Status Tabs
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Active'), findsWidgets);
      expect(find.text('Trialing'), findsWidgets);
      expect(find.text('Past Due'), findsWidgets);
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('No Subscription'), findsWidgets);

      // Customers Table Rows (e.g. Aarav Mehta)
      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('aarav@northwind.example'), findsOneWidget);
      expect(find.text('+91 98765 43210'), findsOneWidget);
    });

    testWidgets('Filtering by search query updates displayed rows',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Diya Rao'), findsOneWidget);

      // Search for "Diya"
      controller.searchController.text = 'Diya';
      await tester.pumpAndSettle();

      expect(find.text('Aarav Mehta'), findsNothing);
      expect(find.text('Diya Rao'), findsOneWidget);
      expect(find.text('Showing 1–1 of 1 customers'), findsOneWidget);
    });

    testWidgets('Modal can be opened and customer registered',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.isModalOpen.value, isFalse);

      // Open Modal
      controller.openRegisterModal();
      await tester.pumpAndSettle();

      expect(find.text('Register customer'), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);

      // Fill in details and register
      controller.fullNameController.text = 'John Doe';
      controller.emailController.text = 'john@example.com';
      controller.mobileController.text = '+91 90000 11111';

      controller.registerCustomer();
      await tester.pumpAndSettle();

      expect(controller.isModalOpen.value, isFalse);
      expect(controller.noticeMessage.value, equals('Customer registered.'));
      expect(find.text('Customer registered.'), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
    });

    testWidgets('Pagination navigation controls update active customer page',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Page 1 displays 1–10 of 12 customers
      expect(find.text('Showing 1–10 of 12 customers'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Actions'), findsOneWidget);

      // Navigate to Page 2
      controller.setPage(2);
      await tester.pumpAndSettle();

      expect(controller.currentPage.value, equals(2));
      expect(find.text('Showing 11–12 of 12 customers'), findsOneWidget);

      // Navigate back to Page 1
      controller.previousPage();
      await tester.pumpAndSettle();

      expect(controller.currentPage.value, equals(1));
      expect(find.text('Showing 1–10 of 12 customers'), findsOneWidget);
    });
  });
}

