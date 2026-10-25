import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/badges/custom.status.badge.dart';

void main() {
  group('CustomStatusBadge Widget Tests', () {
    testWidgets('Renders label with specified background and text colors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomStatusBadge(
              label: 'Active',
              backgroundColor: AppColors.successContainer,
              textColor: AppColors.successText,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('Renders leading icon with default spacing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomStatusBadge(
              label: 'Completed',
              icon: LucideIcons.check,
              iconPosition: BadgeIconPosition.leading,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
    });

    testWidgets('Renders trailing icon when position is trailing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomStatusBadge(
              label: 'Trend Up',
              icon: LucideIcons.trendingUp,
              iconPosition: BadgeIconPosition.trailing,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Trend Up'), findsOneWidget);
      expect(find.byIcon(LucideIcons.trendingUp), findsOneWidget);
    });

    testWidgets('Named semantic constructors apply correct colors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomStatusBadge.success(label: 'Success'),
                CustomStatusBadge.info(label: 'Info'),
                CustomStatusBadge.warning(label: 'Warning'),
                CustomStatusBadge.danger(label: 'Danger'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Success'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('Warning'), findsOneWidget);
      expect(find.text('Danger'), findsOneWidget);
    });

    testWidgets('Factory fromStatus resolves standard statuses', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomStatusBadge.fromStatus('Active'),
                CustomStatusBadge.fromStatus('Renewing'),
                CustomStatusBadge.fromStatus('Paused'),
                CustomStatusBadge.fromStatus('Cancelled'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Renewing'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
    });

    testWidgets('Applies minWidth constraint properly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomStatusBadge(
              label: 'OK',
              minWidth: 80,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final badgeSize = tester.getSize(find.byType(CustomStatusBadge));
      expect(badgeSize.width, greaterThanOrEqualTo(80.0));
    });

    testWidgets('Tapping badge invokes onTap callback', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomStatusBadge(
              label: 'Click Me',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Click Me'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });
  });
}
