import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subsyra/presentation/widgets/fields/custom.textfield.widget.dart';
import 'package:subsyra/presentation/widgets/others/custom.checkbox.widget.dart';

void main() {
  group('CustomCheckbox Widget Tests', () {
    testWidgets('Toggles value when checkbox is tapped', (tester) async {
      bool isChecked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => CustomCheckbox(
                value: isChecked,
                onChanged: (val) {
                  setState(() {
                    isChecked = val;
                  });
                },
              ),
            ),
          ),
        ),
      );

      expect(isChecked, isFalse);

      // Tap checkbox
      await tester.tap(find.byType(CustomCheckbox));
      await tester.pumpAndSettle();

      expect(isChecked, isTrue);
    });
  });

  group('CustomTextField Suggestion Box Tests', () {
    testWidgets('Renders suggestions box when showSuggestions is true and suggestions list is non-empty', (tester) async {
      String? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              hintText: 'Enter email',
              showSuggestions: true,
              suggestions: const ['saurav@subsyra.com', 'admin@subsyra.com'],
              onSuggestionSelected: (val) {
                selected = val;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('saurav@subsyra.com'), findsOneWidget);
      expect(find.text('admin@subsyra.com'), findsOneWidget);

      // Tap suggestion
      await tester.tap(find.text('saurav@subsyra.com'));
      await tester.pumpAndSettle();

      expect(selected, 'saurav@subsyra.com');
    });

    testWidgets('Hides suggestions box when showSuggestions is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              hintText: 'Enter email',
              showSuggestions: false,
              suggestions: ['saurav@subsyra.com'],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('saurav@subsyra.com'), findsNothing);
    });
  });
}

