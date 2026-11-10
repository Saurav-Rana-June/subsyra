import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/subscriptions/subscriptions.screen.dart';
import 'package:subsyra/presentation/subscriptions/views/subscription_details.view.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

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
      home: const Scaffold(body: SubscriptionsScreen()),
    );
  }

  group('SubscriptionsScreen Widget Tests', () {
    testWidgets('Renders all primary sections and paginated rows', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // 1. Dunning banner
      expect(find.text(SubscriptionsController.dunningTitle), findsOneWidget);
      expect(
        find.text(SubscriptionsController.dunningDescription),
        findsOneWidget,
      );
      expect(find.text('Pay Now'), findsNWidgets(2));

      // 2. Downgrade banner
      expect(find.text(SubscriptionsController.downgradeTitle), findsOneWidget);
      expect(
        find.text(SubscriptionsController.downgradeDescription),
        findsOneWidget,
      );
      expect(find.text('Keep Current Plan'), findsOneWidget);

      // 3. Hero Card
      expect(find.text('Enterprise Plan'), findsOneWidget);
      expect(find.text('₹4,999'), findsOneWidget);
      expect(find.text(' / month'), findsOneWidget);
      expect(find.text('Billing period'), findsOneWidget);
      expect(
        find.text('15 days elapsed · 16 days remaining'),
        findsOneWidget,
      );
      expect(find.text('Change Plan'), findsOneWidget);
      expect(find.text('View Invoices'), findsOneWidget);
      expect(find.text('Cancel Subscription'), findsOneWidget);

      // 4. Filter tabs
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Active'), findsWidgets);
      expect(find.text('Trialing'), findsWidgets);
      expect(find.text('Past Due'), findsWidgets);
      expect(find.text('Paused'), findsWidgets);
      expect(find.text('Pending Payment'), findsWidgets);
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('Expired'), findsWidgets);

      // 5. Search field
      expect(find.text('Search plan, customer or ID'), findsOneWidget);

      // 6. Page 1 Data table rows (5 per page)
      expect(find.text('Northwind Labs'), findsOneWidget);
      expect(find.text('#SUB-1042'), findsWidgets);
      expect(find.text('Acme Studio'), findsOneWidget);
      expect(find.text('Brightloop Co.'), findsOneWidget);
      expect(find.text('Orbit Health'), findsOneWidget);
      expect(find.text('Pinecrest Retail'), findsOneWidget);
      expect(find.text('Lumen Media'), findsNothing);

      // 7. Footer
      expect(find.text('Showing 1–5 of 8 subscriptions'), findsOneWidget);

      // 8. Navigate to Page 2
      controller.nextPage();
      await tester.pumpAndSettle();
      expect(find.text('Lumen Media'), findsOneWidget);
      expect(find.text('Vantage Cloud'), findsOneWidget);
      expect(find.text('Kestrel Analytics'), findsOneWidget);
      expect(find.text('Showing 6–8 of 8 subscriptions'), findsOneWidget);
    });

    testWidgets('Status tab filter filters table rows dynamically', (
      tester,
    ) async {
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
      expect(find.text('Showing 1–1 of 1 subscriptions'), findsOneWidget);

      // Filter by All to reset
      final allTab = find.widgetWithText(InkWell, 'All');
      await tester.tap(allTab);
      await tester.pumpAndSettle();

      expect(controller.selectedFilter.value, 'All');
      expect(controller.filteredSubscriptions.length, 8);
      expect(find.text('Showing 1–5 of 8 subscriptions'), findsOneWidget);
    });

    testWidgets('Search input filters table rows by customer, plan or ID', (
      tester,
    ) async {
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
      expect(find.text('Showing 1–1 of 1 subscriptions'), findsOneWidget);

      // Empty query shows empty state when nothing matches
      await tester.enterText(searchInput, 'NonExistentPlan');
      await tester.pumpAndSettle();

      expect(controller.filteredSubscriptions.length, 0);
      expect(find.text('No subscriptions match your filters.'), findsOneWidget);
      expect(find.text('No subscriptions'), findsOneWidget);
    });

    testWidgets('Action buttons open modals and trigger callbacks cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap Pay Now banner button & dismiss confirmation modal
      await tester.tap(find.widgetWithText(ElevatedButton, 'Pay Now'));
      await tester.pumpAndSettle();
      expect(find.text('Proceed to Payment'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Tap Keep Current Plan & dismiss confirmation modal
      await tester.tap(find.text('Keep Current Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Dismiss'), findsOneWidget);
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      // Tap Change Plan & dismiss confirmation modal
      await tester.tap(find.text('Change Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Change Subscription Plan'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Tap View Invoices
      await tester.tap(find.text('View Invoices'));
      await tester.pump(const Duration(seconds: 4));

      // Tap Cancel Subscription & dismiss modal
      await tester.tap(find.text('Cancel Subscription'));
      await tester.pumpAndSettle();
      expect(find.text('Keep Subscription'), findsOneWidget);
      await tester.tap(find.text('Keep Subscription'));
      await tester.pumpAndSettle();
    });

    testWidgets('Dynamic API DTO mapping and conditional banners update UI', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final now = DateTime.now().toUtc();
      final dto = SubscriptionDto(
        id: 201,
        userId: 5,
        planId: 2,
        status: 'PAUSED',
        priceAmount: 249900,
        billingInterval: 'month',
        currentPeriodStart: now.subtract(const Duration(days: 10)),
        currentPeriodEnd: now.add(const Duration(days: 20)),
        plan: const PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 249900,
          billingInterval: 'month',
        ),
        user: UserModel(
          id: 5,
          fullName: 'Maya Lin',
          emailAddress: 'maya@lin.io',
          mobileNumber: '9876543210',
          role: UserRole.customer,
        ),
      );

      final mappedItem = SubscriptionItem.fromDto(dto);
      expect(mappedItem.id, '#SUB-201');
      expect(mappedItem.customer, 'Maya Lin');
      expect(mappedItem.plan, 'Growth');
      expect(mappedItem.status, 'Paused');
      expect(mappedItem.price, '₹2,499 / mo');
      expect(mappedItem.action, 'Resume');

      controller.subscriptionsList.assignAll([mappedItem]);
      controller.hasLoadedFromApi.value = true;
      await tester.pumpAndSettle();

      // Banners should auto-hide since there is no Past Due or pending downgrade
      expect(find.text('Keep Current Plan'), findsNothing);
      expect(find.text('Pay Now'), findsNothing);

      // Hero & table should reflect live Paused Growth subscription
      expect(find.text('Growth Plan'), findsOneWidget);
      expect(find.text('Maya Lin'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
    });

    testWidgets('SubscriptionDetailsView renders dynamic invoices, payment method, and activity', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final detailsController = Get.put<SubscriptionDetailsController>(
        SubscriptionDetailsController(),
      );

      final now = DateTime.now().toUtc();
      final subDto = SubscriptionDto(
        id: 305,
        userId: 9,
        planId: 3,
        status: 'ACTIVE',
        priceAmount: 499900,
        billingInterval: 'year',
        currentPeriodStart: now.subtract(const Duration(days: 60)),
        currentPeriodEnd: now.add(const Duration(days: 305)),
        createdAt: now.subtract(const Duration(days: 60)),
        plan: const PlanPricingDto(
          id: 3,
          name: 'Enterprise',
          priceAmount: 499900,
          billingInterval: 'year',
        ),
        user: UserModel(
          id: 9,
          fullName: 'Nova Bio',
          emailAddress: 'finance@novabio.io',
          mobileNumber: '9123456789',
          role: UserRole.customer,
        ),
      );

      final subItem = SubscriptionItem.fromDto(subDto);
      detailsController.currentSubscription.value = subItem;
      detailsController.hasLoadedDetailsFromApi.value = true;
      detailsController.paymentMethod.value = const PaymentMethodDto(
        methodType: 'CARD',
        label: 'Mastercard ending 8888',
        last4: '8888',
        expiry: '12/29',
      );
      detailsController.invoices.assignAll([
        SubscriptionInvoiceRecord.fromDto(
          InvoiceDto(
            id: 77,
            invoiceNumber: 'INV-2026-9901',
            userId: 9,
            subscriptionId: 305,
            subtotal: 499900,
            totalAmount: 499900,
            status: 'PAID',
            billingReason: 'SUBSCRIPTION_CREATE',
            createdAt: now,
          ),
        ),
      ]);
      detailsController.events.assignAll([
        SubscriptionActivityEvent.fromDto(
          SubscriptionActivityDto(
            id: 'audit_99',
            action: 'CREATE_SUBSCRIPTION',
            title: 'Subscription started',
            description: 'Started on Enterprise Annual plan.',
            timestamp: now,
            variant: 'success',
          ),
          hasLine: false,
        ),
      ]);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SubscriptionDetailsView(item: subItem),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Downgrade banner should be hidden when pendingPlanId is null
      expect(find.text('Keep Current Plan'), findsNothing);

      // Dynamic customer, payment method, invoice, and activity
      expect(find.text('Enterprise Plan'), findsOneWidget);
      expect(find.text('Nova Bio'), findsOneWidget);
      expect(find.text('finance@novabio.io'), findsOneWidget);
      expect(find.text('Mastercard ending 8888'), findsOneWidget);
      expect(find.text('Expires 12/29'), findsOneWidget);
      expect(find.text('INV-2026-9901'), findsOneWidget);
      expect(find.text('Subscription started'), findsOneWidget);
      expect(find.text('Started on Enterprise Annual plan.'), findsOneWidget);
    });

    testWidgets('Renders CustomListLoaderWidget cleanly on loading state across desktop & mobile', (
      tester,
    ) async {
      // Desktop viewport
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      controller.isLoading.value = true;
      await tester.pumpWidget(buildTestApp());
      await tester.pump();
      expect(find.byType(CustomListLoaderWidget), findsOneWidget);

      // Mobile viewport (compact preset & horizontal scroll check)
      tester.view.physicalSize = const Size(375, 812);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomListLoaderWidget.compact(
                showLeadingAvatar: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CustomListLoaderWidget), findsOneWidget);
    });
  });
}
