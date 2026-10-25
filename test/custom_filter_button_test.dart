import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.filter.button.dart';

void main() {
  group('CustomFilterButton Widget Tests', () {
    testWidgets('Renders value text and trailing chevron down icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomFilterButton<String>(
              value: 'Last 30 Days',
              items: const ['Last 7 Days', 'Last 30 Days', 'Last 90 Days'],
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Last 30 Days'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
    });

    testWidgets('Renders leading icon when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomFilterButton<String>(
              value: 'All Plans',
              icon: LucideIcons.filter,
              items: const ['All Plans', 'Starter', 'Pro'],
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.filter), findsOneWidget);
      expect(find.text('All Plans'), findsOneWidget);
    });

    testWidgets('Tapping button opens dropdown menu with items and checkmark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomFilterButton<String>(
              value: 'Active',
              items: const ['All', 'Active', 'Renewing', 'Paused'],
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on the button to open the popup menu
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();

      // Menu options should now be visible
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Renewing'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      // Active item should display checkmark icon
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
    });

    testWidgets('Selecting a dropdown option triggers onSelected callback', (tester) async {
      String? selectedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomFilterButton<String>(
              value: 'Last 30 Days',
              items: const ['Last 7 Days', 'Last 30 Days', 'Last 90 Days'],
              onSelected: (val) => selectedResult = val,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open menu
      await tester.tap(find.text('Last 30 Days'));
      await tester.pumpAndSettle();

      // Select 'Last 7 Days'
      await tester.tap(find.text('Last 7 Days'));
      await tester.pumpAndSettle();

      expect(selectedResult, 'Last 7 Days');
    });

    testWidgets('Displays custom fixed label when specified', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomFilterButton<String>(
              label: 'Filter by Plan',
              value: 'Pro',
              items: const ['Starter', 'Pro', 'Enterprise'],
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Filter by Plan'), findsOneWidget);
    });
  });
}
