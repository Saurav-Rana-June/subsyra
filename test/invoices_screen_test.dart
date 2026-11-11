import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/invoices/invoices.screen.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late InvoicesController controller;

  setUp(() {
    Get.reset();
    controller = Get.put<InvoicesController>(InvoicesController());
  });

  tearDown(() {
    Get.reset();
  });

  Widget buildTestApp({bool showStandaloneHeader = true}) {
    return GetMaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: InvoicesScreen(showStandaloneHeader: showStandaloneHeader),
      ),
    );
  }

  group('InvoicesController Unit Tests', () {
    test('Initial KPI metrics match specification totals', () {
      expect(controller.totalInvoicedAmount.round(), equals(23001));
      expect(controller.collectedPaidAmount.round(), equals(17988));
      expect(controller.pendingOpenAmount.round(), equals(3244));
      expect(controller.uncollectibleAmount.round(), equals(1769));

      expect(controller.effectiveInvoices.length, equals(12));
      expect(controller.openCount, equals(2));
      expect(controller.badCount, equals(1));
      expect(controller.collectedPercentage, equals(78));
    });

    test('Status filtering correctly narrows list', () {
      expect(controller.filteredInvoices.length, equals(12));

      controller.onStatusFilter('PAID');
      expect(controller.filteredInvoices.length, equals(7));
      expect(controller.filteredInvoices.every((i) => i.status == 'PAID'), isTrue);

      controller.onStatusFilter('OPEN');
      expect(controller.filteredInvoices.length, equals(2));
      expect(controller.filteredInvoices.every((i) => i.status == 'OPEN'), isTrue);

      controller.onStatusFilter('All');
      expect(controller.filteredInvoices.length, equals(12));
    });

    test('Search filter matches invoice number, customer name, and customer email', () {
      controller.onSearch('Aarav');
      expect(controller.filteredInvoices.length, equals(2));
      expect(controller.filteredInvoices.every((i) => i.customerName == 'Aarav Mehta'), isTrue);

      controller.onSearch('northwind.example');
      expect(controller.filteredInvoices.length, equals(2));

      controller.onSearch('1039');
      expect(controller.filteredInvoices.length, equals(1));
      expect(controller.filteredInvoices.first.customerName, equals('Kabir Shah'));

      controller.onSearch('NonExistentKeyword');
      expect(controller.filteredInvoices, isEmpty);

      controller.onSearch('');
      expect(controller.filteredInvoices.length, equals(12));
    });

    test('Reason filter narrows results by invoice reason', () {
      controller.onReasonFilter('Subscription Create');
      expect(controller.filteredInvoices.length, equals(3));
      expect(
        controller.filteredInvoices.every((i) => i.reasonKey == 'SUBSCRIPTION_CREATE'),
        isTrue,
      );

      controller.onReasonFilter('Upgrade Proration');
      expect(controller.filteredInvoices.length, equals(2));
      expect(
        controller.filteredInvoices.every((i) => i.reasonKey == 'UPGRADE_PRORATION'),
        isTrue,
      );

      controller.onReasonFilter('All');
      expect(controller.filteredInvoices.length, equals(12));
    });

    test('Invoice selection opens drawer and marks as paid / void works', () {
      final target = controller.effectiveInvoices.firstWhere((i) => i.status == 'OPEN');
      controller.openInvoice(target);

      expect(controller.selectedInvoice.value, isNotNull);

      controller.markAsPaid(target);
      expect(
        controller.effectiveInvoices.firstWhere((i) => i.id == target.id).status,
        equals('PAID'),
      );

      final draft = controller.effectiveInvoices.firstWhere((i) => i.status == 'DRAFT');
      controller.voidInvoice(draft);
      expect(
        controller.effectiveInvoices.firstWhere((i) => i.id == draft.id).status,
        equals('VOID'),
      );
    });
  });

  group('InvoicesScreen Widget Tests', () {
    testWidgets('Renders all primary sections matching design template', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Standalone Header
      expect(find.text('Invoices'), findsWidgets);
      expect(find.text('Issued invoices, tax receipts & overdue items'), findsOneWidget);
      expect(find.text('Export CSV'), findsOneWidget);
      expect(find.text('Create Manual Invoice'), findsOneWidget);

      // 4 KPI Metric Cards
      expect(find.text('Total Invoiced'), findsOneWidget);
      expect(find.text('₹23,001'), findsOneWidget);

      expect(find.text('Collected / Paid'), findsOneWidget);
      expect(find.text('₹17,988'), findsOneWidget);

      expect(find.text('Pending / Open'), findsOneWidget);
      expect(find.text('₹3,244'), findsOneWidget);

      expect(find.text('Uncollectible / Past Due'), findsOneWidget);
      expect(find.text('₹1,769'), findsOneWidget);

      // Filter Tabs & Search
      expect(find.text('Paid'), findsWidgets);
      expect(find.text('Open'), findsWidgets);
      expect(find.text('Draft'), findsWidgets);
      expect(find.text('Uncollectible'), findsWidgets);
      expect(find.text('Void'), findsWidgets);

      // Data Table Columns
      expect(find.text('Invoice #'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Reason'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Actions'), findsOneWidget);

      // Invoices rows
      expect(find.text('INV-20261024-1042'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsWidgets);
      expect(find.text('Enterprise Plan'), findsWidgets);
    });

    testWidgets('Tapping invoice row opens details drawer', (tester) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('INV-20261024-1042'), findsOneWidget);
      await tester.tap(find.text('INV-20261024-1042'));
      await tester.pumpAndSettle();

      expect(controller.selectedInvoice.value, isNotNull);
      expect(find.text('aarav@northwind.example'), findsWidgets);
    });

    testWidgets('Renders CustomListLoaderWidget on loading and live DTO/summary data', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      controller.isLoading.value = true;
      await tester.pumpWidget(buildTestApp());
      await tester.pump();
      expect(find.byType(CustomKpiCardLoader), findsNWidgets(4));
      expect(find.byType(CustomListLoaderWidget), findsOneWidget);

      final now = DateTime.now().toUtc();
      final dto = InvoiceDto(
        id: 91,
        invoiceNumber: 'INV-20261111-0091',
        userId: 7,
        subscriptionId: 44,
        subtotal: 499900,
        taxAmount: 0,
        totalAmount: 499900,
        status: 'OPEN',
        billingReason: 'SUBSCRIPTION_CYCLE',
        createdAt: now,
        dueDate: now.add(const Duration(days: 7)),
        planName: 'Enterprise',
        user: UserModel(
          id: 7,
          fullName: 'Riya Kapoor',
          emailAddress: 'riya@kapoor.io',
          mobileNumber: '9876543210',
          role: UserRole.customer,
        ),
      );

      final item = InvoiceItem.fromDto(dto);
      expect(item.customerName, 'Riya Kapoor');
      expect(item.customerEmail, 'riya@kapoor.io');
      expect(item.plan, 'Enterprise Plan');
      expect(item.reasonLabel, 'Renewal');
      expect(item.totalFormatted, '₹4999.00');

      controller.invoicesList.assignAll([item]);
      controller.summary.value = const InvoiceSummaryDto(
        totalInvoicedAmount: 499900,
        collectedPaidAmount: 0,
        pendingOpenAmount: 499900,
        uncollectibleAmount: 0,
        totalCount: 1,
        paidCount: 0,
        openCount: 1,
        draftCount: 0,
        uncollectibleCount: 0,
        voidCount: 0,
        collectedPercentage: 0,
        growthPercentage: 25.0,
      );
      controller.hasLoadedFromApi.value = true;
      controller.isLoading.value = false;
      await tester.pumpAndSettle();

      expect(find.text('INV-20261111-0091'), findsOneWidget);
      expect(find.text('Riya Kapoor'), findsOneWidget);
      expect(find.text('↗ 25%'), findsOneWidget);
      expect(find.text('₹4,999'), findsNWidgets(2));
    });
  });
}
