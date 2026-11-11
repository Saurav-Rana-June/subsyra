import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Global InvoiceViewerWidget Tests', () {
    testWidgets('Renders invoice details, ledger, and triggers action callbacks',
        (tester) async {
      var printTriggered = false;
      var downloadTriggered = false;
      var closeTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                InvoiceViewerWidget(
                  invoiceNumber: 'INV-2026-9999',
                  status: 'PAID',
                  billedToName: 'Test Corporation',
                  billedToEmail: 'billing@testcorp.example',
                  issuedDate: '15.02.2026',
                  dueDate: '15.02.2026',
                  lineItems: const [
                    CustomLedgerLineItem(
                      title: 'Standard Tier (Annual)',
                      subtitle: '15 Feb 2026 – 15 Feb 2027',
                      amount: '₹12,000.00',
                    ),
                  ],
                  summaryRows: const [
                    CustomLedgerSummaryRow(
                      label: 'Subtotal',
                      value: '₹12,000.00',
                    ),
                    CustomLedgerSummaryRow(
                      label: 'GST (18%)',
                      value: '₹2,160.00',
                    ),
                    CustomLedgerSummaryRow(
                      label: 'Total',
                      value: '₹14,160.00',
                      isTotal: true,
                    ),
                  ],
                  paidLabel: 'Paid on 15.02.2026 via NetBanking',
                  onClose: () => closeTriggered = true,
                  onPrint: () => printTriggered = true,
                  onDownloadPdf: () => downloadTriggered = true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INV-2026-9999'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);
      expect(find.text('Test Corporation'), findsOneWidget);
      expect(find.text('billing@testcorp.example'), findsOneWidget);
      expect(find.text('Standard Tier (Annual)'), findsOneWidget);
      expect(find.text('GST (18%)'), findsOneWidget);
      expect(find.text('₹14,160.00'), findsOneWidget);
      expect(find.text('Paid on 15.02.2026 via NetBanking'), findsOneWidget);

      // Tap Print
      await tester.tap(find.text('Print'));
      await tester.pumpAndSettle();
      expect(printTriggered, isTrue);

      // Tap Download PDF
      await tester.tap(find.text('Download PDF'));
      await tester.pumpAndSettle();
      expect(downloadTriggered, isTrue);

      // Tap Close
      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();
      expect(closeTriggered, isTrue);
    });
  });

  group('Global IssueRefundModalWidget Tests', () {
    testWidgets('Renders balance breakdown, switches full/partial, and validates amount',
        (tester) async {
      RefundResult? emittedResult;
      var closed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                IssueRefundModalWidget(
                  payment: const RefundPaymentDetails(
                    paymentId: 'pay_xyz789',
                    method: 'UPI · Google Pay',
                    amount: 5000.0,
                    refundedAmount: 1000.0,
                  ),
                  onClose: () => closed = true,
                  onConfirm: (res) => emittedResult = res,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Issue refund'), findsOneWidget);
      expect(find.text('pay_xyz789 · UPI · Google Pay'), findsOneWidget);
      expect(find.text('Amount paid'), findsOneWidget);
      expect(find.text('₹5000.00'), findsOneWidget);
      expect(find.text('Already refunded'), findsOneWidget);
      expect(find.text('₹1000.00'), findsOneWidget);
      expect(find.text('Refundable balance'), findsOneWidget);
      expect(find.text('₹4000.00'), findsOneWidget);

      // Switch to Partial refund
      await tester.tap(find.text('Partial refund'));
      await tester.pumpAndSettle();

      // Enter an amount exceeding refundable balance (e.g. 5000)
      await tester.enterText(find.byType(TextField).first, '5000');
      await tester.tap(find.text('Issue Refund'));
      await tester.pumpAndSettle();

      expect(
        find.text('Amount can’t exceed the refundable balance of ₹4000.00.'),
        findsOneWidget,
      );
      expect(emittedResult, isNull);

      // Enter a valid partial refund amount (e.g. 1500)
      await tester.enterText(find.byType(TextField).first, '1500');
      await tester.enterText(find.byType(TextField).last, 'Customer request');
      await tester.tap(find.text('Issue Refund'));
      await tester.pumpAndSettle();

      expect(emittedResult, isNotNull);
      expect(emittedResult!.amount, equals(1500.0));
      expect(emittedResult!.isFull, isFalse);
      expect(emittedResult!.reason, equals('Customer request'));

      // Close modal
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('Static IssueRefundModalWidget.show displays dialog and returns result',
        (tester) async {
      RefundResult? modalResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    modalResult = await IssueRefundModalWidget.show(
                      context: context,
                      paymentId: 'pay_dialog123',
                      paymentMethod: 'Credit Card',
                      amount: 2500.0,
                    );
                  },
                  child: const Text('Open Refund Modal'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Issue refund'), findsNothing);

      await tester.tap(find.text('Open Refund Modal'));
      await tester.pumpAndSettle();

      expect(find.text('Issue refund'), findsOneWidget);
      expect(find.text('pay_dialog123 · Credit Card'), findsOneWidget);

      // Confirm full refund
      await tester.tap(find.text('Issue Refund'));
      await tester.pumpAndSettle();

      expect(find.text('Issue refund'), findsNothing);
      expect(modalResult, isNotNull);
      expect(modalResult!.amount, equals(2500.0));
      expect(modalResult!.isFull, isTrue);
    });
  });

  group('Global CustomDrawerWidget Overlay Layering Tests', () {
    testWidgets(
        'Hoists drawer into root Overlay above sidebar/topbar and allows dialogs above it',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var topbarTapped = false;
      var dialogConfirmed = false;
      var isOpen = true;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: Row(
                  children: [
                    const SizedBox(width: 240, child: Text('Sidebar')),
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox(
                            height: 64,
                            child: TextButton(
                              onPressed: () => topbarTapped = true,
                              child: const Text('Topbar Action'),
                            ),
                          ),
                          Expanded(
                            child: Stack(
                              children: [
                                const Center(child: Text('Nested Screen Body')),
                                if (isOpen)
                                  Builder(
                                    builder: (nestedContext) {
                                      return CustomDrawerWidget(
                                        key: const Key('root_overlay_drawer'),
                                        title: 'Root Overlay Drawer',
                                        onClose: () =>
                                            setState(() => isOpen = false),
                                        child: Column(
                                          children: [
                                            ElevatedButton(
                                              onPressed: () async {
                                                final ok =
                                                    await CustomConfirmationModal
                                                        .show(
                                                  context: nestedContext,
                                                  title: 'Confirm Action',
                                                  message:
                                                      'Should appear above drawer',
                                                  confirmText: 'Confirm',
                                                );
                                                if (ok == true) {
                                                  dialogConfirmed = true;
                                                }
                                              },
                                              child: const Text('Open Modal'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Verify drawer panel renders full-height (0..800), covering topbar & sidebar.
      expect(find.text('Root Overlay Drawer'), findsOneWidget);
      final drawerMaterial = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('root_overlay_drawer')),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(drawerMaterial, equals(const Rect.fromLTWH(0, 0, 1280, 800)));

      // Tapping where the Topbar button lives hits the drawer barrier instead of topbar.
      await tester.tap(find.text('Topbar Action'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(topbarTapped, isFalse);
      expect(isOpen, isFalse);

      // Re-open drawer to verify dialogs pushed from nested screen still appear above it.
      isOpen = true;
      await tester.pumpWidget(Container()); // reset clean state for second check
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Builder(
                  builder: (nestedContext) => CustomDrawerWidget(
                    title: 'Overlay Host Drawer',
                    onClose: () {},
                    child: ElevatedButton(
                      onPressed: () async {
                        final ok = await CustomConfirmationModal.show(
                          context: nestedContext,
                          title: 'Confirm Above Drawer',
                          message: 'Dialog above root overlay drawer',
                          confirmText: 'Confirm Now',
                        );
                        if (ok == true) {
                          dialogConfirmed = true;
                        }
                      },
                      child: const Text('Trigger Confirmation'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trigger Confirmation'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm Above Drawer'), findsOneWidget);
      await tester.tap(find.text('Confirm Now'));
      await tester.pumpAndSettle();
      expect(dialogConfirmed, isTrue);
    });
  });
}

