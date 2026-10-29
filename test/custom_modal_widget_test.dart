import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('CustomModalWidget Component Tests', () {
    testWidgets('Renders header with title, subtitle, close button and footer',
        (tester) async {
      var closed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                CustomModalWidget(
                  title: 'Test Modal',
                  subtitle: 'This is a test modal description.',
                  onClose: () => closed = true,
                  footer: const Text('Modal Footer Actions'),
                  child: const Text('Modal Body Content'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Modal'), findsOneWidget);
      expect(find.text('This is a test modal description.'), findsOneWidget);
      expect(find.text('Modal Body Content'), findsOneWidget);
      expect(find.text('Modal Footer Actions'), findsOneWidget);
      expect(find.byIcon(LucideIcons.x), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
    });

    testWidgets('Supports custom header leading icon and divider lines',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                CustomModalWidget(
                  title: 'Danger Zone',
                  subtitle: 'Proceed with caution',
                  showHeaderDivider: true,
                  showFooterDivider: true,
                  headerLeading: Icon(LucideIcons.alertTriangle, key: Key('leading-icon')),
                  footer: Text('Confirm Deletion'),
                  child: Text('Delete this item permanently?'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('leading-icon')), findsOneWidget);
      expect(find.text('Danger Zone'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('CustomModalWidget.show static helper displays modal dialog',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    CustomModalWidget.show(
                      context: context,
                      builder: (ctx, close) => CustomModalWidget(
                        isOverlay: false,
                        title: 'Dialog Mode',
                        onClose: close,
                        child: const Text('Opened via CustomModalWidget.show'),
                      ),
                    );
                  },
                  child: const Text('Open Dialog'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dialog Mode'), findsNothing);

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Dialog Mode'), findsOneWidget);
      expect(find.text('Opened via CustomModalWidget.show'), findsOneWidget);

      // Close dialog
      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();

      expect(find.text('Dialog Mode'), findsNothing);
    });
  });
}
