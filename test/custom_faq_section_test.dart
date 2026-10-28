import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/others/custom.faq.section.dart';

void main() {
  group('CustomFaqSection & CustomFaqItem Tests', () {
    testWidgets('Renders full-width FAQ section with title and items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomFaqSection(
                title: 'Frequently Asked Questions',
                subtitle: 'Find answers to common questions',
                items: [
                  const CustomFaqItemData(
                    question: 'Question 1',
                    answer: 'Answer 1',
                    isOpen: false,
                  ),
                  const CustomFaqItemData(
                    question: 'Question 2',
                    answer: 'Answer 2',
                    isOpen: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(find.text('Find answers to common questions'), findsOneWidget);
      expect(find.text('Question 1'), findsOneWidget);
      expect(find.text('Question 2'), findsOneWidget);

      // Question 1 is closed -> Answer 1 is not shown
      expect(find.text('Answer 1'), findsNothing);

      // Question 2 is open -> Answer 2 is shown
      expect(find.text('Answer 2'), findsOneWidget);

      // Verify full width (spans full Scaffold width 800)
      final RenderBox box = tester.renderObject(find.byType(CustomFaqSection));
      expect(box.size.width, 800.0);
    });

    testWidgets('Toggles FAQ item on tap when using CustomFaqItem', (tester) async {
      bool isOpen = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: CustomFaqItem(
                  question: 'Can I cancel anytime?',
                  answer: 'Yes, cancel anytime.',
                  isOpen: isOpen,
                  onToggle: () {
                    setState(() {
                      isOpen = !isOpen;
                    });
                  },
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Can I cancel anytime?'), findsOneWidget);
      expect(find.text('Yes, cancel anytime.'), findsNothing);

      // Tap header to expand
      await tester.tap(find.text('Can I cancel anytime?'));
      await tester.pumpAndSettle();

      expect(isOpen, isTrue);
      expect(find.text('Yes, cancel anytime.'), findsOneWidget);

      // Tap header again to collapse
      await tester.tap(find.text('Can I cancel anytime?'));
      await tester.pumpAndSettle();

      expect(isOpen, isFalse);
      expect(find.text('Yes, cancel anytime.'), findsNothing);
    });

    testWidgets('Renders custom children and custom answer widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: CustomFaqSection(
              title: null,
              children: [
                CustomFaqItem(
                  question: 'Custom item question',
                  customAnswer: Text('Custom answer widget content'),
                  isOpen: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom item question'), findsOneWidget);
      expect(find.text('Custom answer widget content'), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsNothing);
    });
  });
}
