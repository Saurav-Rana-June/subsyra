import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/presentation/customers/controllers/customer_details.controller.dart';
import 'package:subsyra/presentation/customers/view/customer_details.view.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late CustomerDetailsController controller;

  setUp(() {
    Get.reset();
    controller = Get.put<CustomerDetailsController>(CustomerDetailsController());
  });

  tearDown(() {
    Get.reset();
  });

  group('CustomerDetailsView & Controller Tests', () {
    testWidgets('Renders profile header card and default Profile tab',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomerDetailsView(showStandaloneHeader: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top Header
      expect(find.text('Customer Details'), findsOneWidget);
      expect(find.text('Customers / Aarav Mehta'), findsOneWidget);

      // Profile Header Card
      expect(find.text('Aarav Mehta'), findsWidgets);
      expect(find.text('CUSTOMER'), findsWidgets);
      expect(find.text('Active'), findsWidgets);
      expect(find.text('aarav@northwind.example'), findsWidgets);
      expect(find.text('+91 98765 43210'), findsWidgets);
      expect(find.text('Total spent'), findsOneWidget);
      expect(find.text('₹59,988'), findsOneWidget);
      expect(find.text('Customer since'), findsWidgets);

      // Tabs
      expect(find.text('Profile'), findsWidgets);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);

      // Default Profile Tab Info
      expect(find.text('Account information'), findsOneWidget);
      expect(find.text('Customer ID'), findsOneWidget);
      expect(find.text('usr_8f3a21c9'), findsOneWidget);
    });

    testWidgets('Switching tabs displays Subscriptions, Invoices, Payments & Activity',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomerDetailsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Switch to Subscriptions Tab
      controller.setTab('Subscriptions');
      await tester.pumpAndSettle();

      expect(find.text('Enterprise Plan'), findsWidgets);
      expect(find.text('Current billing period'), findsOneWidget);
      expect(find.text('Subscription history'), findsOneWidget);

      // 2. Switch to Invoices Tab
      controller.setTab('Invoices');
      await tester.pumpAndSettle();

      expect(find.text('Invoices & billing ledger'), findsOneWidget);
      expect(find.text('INV-2026-0187'), findsOneWidget);

      // 3. Switch to Payments Tab
      controller.setTab('Payments');
      await tester.pumpAndSettle();

      expect(find.text('Payments & refund history'), findsOneWidget);
      expect(find.text('order_PkX1aB'), findsOneWidget);

      // 4. Switch to Activity Tab
      controller.setTab('Activity');
      await tester.pumpAndSettle();

      expect(find.text('Activity & audit trail'), findsOneWidget);
      expect(find.text('REFUND_ISSUED'), findsOneWidget);
    });

    testWidgets('Edit profile modal allows updating customer information',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomerDetailsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.isEditModalOpen.value, isFalse);

      controller.openEditModal();
      await tester.pumpAndSettle();

      expect(controller.isEditModalOpen.value, isTrue);
      expect(find.text('Edit profile'), findsOneWidget);

      // Update name
      controller.editNameController.text = 'Aarav Mehta Updated';
      controller.saveProfile();
      await tester.pumpAndSettle();

      expect(controller.isEditModalOpen.value, isFalse);
      expect(controller.profile.value.name, equals('Aarav Mehta Updated'));
      expect(controller.noticeMessage.value, equals('Profile updated.'));
      expect(find.text('Profile updated.'), findsNothing);
    });

    testWidgets('Cancelling and reactivating subscription works cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomerDetailsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      controller.setTab('Subscriptions');
      await tester.pumpAndSettle();

      expect(controller.isSubActive, isTrue);

      controller.openCancelModal();
      await tester.pumpAndSettle();

      expect(controller.isCancelModalOpen.value, isTrue);
      expect(find.text('Cancel subscription?'), findsOneWidget);

      controller.confirmCancelSubscription();
      await tester.pumpAndSettle();

      expect(controller.isSubActive, isFalse);
      expect(controller.subStatus.value, equals('Cancelled'));

      controller.reactivateSubscription();
      await tester.pumpAndSettle();

      expect(controller.isSubActive, isTrue);
      expect(controller.noticeMessage.value, equals('Subscription reactivated.'));
      expect(find.text('Subscription reactivated.'), findsNothing);
    });

    testWidgets(
        'Invoice drawer opens with CustomDrawerWidget and displays invoice details',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: CustomerDetailsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.selectedInvoice.value, isNull);

      // Open drawer for the first invoice
      final invoice = controller.invoicesList.first;
      controller.openInvoiceDrawer(invoice);
      await tester.pumpAndSettle();

      expect(controller.selectedInvoice.value, isNotNull);
      expect(find.byType(CustomDrawerWidget), findsOneWidget);
      expect(find.byType(CustomLedgerWidget), findsOneWidget);
      expect(find.text(invoice.number), findsWidgets);
      expect(find.text('Billed to'), findsOneWidget);
      expect(find.text('Enterprise Plan (monthly)'), findsOneWidget);
      expect(find.text('GST (18%)'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(find.text('Download PDF'), findsWidgets);

      // Close drawer
      controller.closeInvoiceDrawer();
      await tester.pumpAndSettle();

      expect(controller.selectedInvoice.value, isNull);
      expect(find.byType(CustomDrawerWidget), findsNothing);
    });
  });
}

