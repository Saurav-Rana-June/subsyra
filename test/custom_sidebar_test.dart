import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('CustomSidebar Widget Tests', () {
    testWidgets('Renders all 8 Subsyra subscription billing suite items when expanded', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomSidebar(
              isCollapsed: false,
              currentRoute: Routes.dashboard,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Plans'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Tapping on a sidebar item triggers onItemSelected', (tester) async {
      SidebarItem? selectedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSidebar(
              isCollapsed: false,
              currentRoute: Routes.dashboard,
              onItemSelected: (item) => selectedItem = item,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Subscriptions'));
      await tester.pumpAndSettle();

      expect(selectedItem, isNotNull);
      expect(selectedItem!.title, 'Subscriptions');
      expect(selectedItem!.route, Routes.subscriptions);
    });

    testWidgets('Renders collapsed icon-only mode with expand button', (tester) async {
      bool toggleCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSidebar(
              isCollapsed: true,
              onToggleCollapse: () => toggleCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Titles are hidden in compact mode
      expect(find.text('Dashboard'), findsNothing);
      expect(find.text('Subscriptions'), findsNothing);

      // Expand button is present
      final expandBtn = find.byTooltip('Expand Sidebar');
      expect(expandBtn, findsOneWidget);

      await tester.tap(expandBtn);
      await tester.pumpAndSettle();

      expect(toggleCalled, isTrue);
    });
  });
}
