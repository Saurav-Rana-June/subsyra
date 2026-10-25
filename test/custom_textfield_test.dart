import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('CustomTextField Widget Tests', () {
    testWidgets('Renders label, hintText, prefixIcon, and suffixIcon properly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Work Email',
              hintText: 'name@company.com',
              prefixIcon: Icon(LucideIcons.mail),
              suffixIcon: Icon(LucideIcons.check),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Work Email'), findsOneWidget);
      expect(find.text('name@company.com'), findsOneWidget);
      expect(find.byIcon(LucideIcons.mail), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
    });

    testWidgets('Renders FontAwesome icons using prefixIconData and suffixIconData', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Email',
              prefixIconData: AppIcons.email,
              suffixIconData: AppIcons.lock,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FaIcon), findsNWidgets(2));
      expect(find.byIcon(AppIcons.email.data), findsOneWidget);
      expect(find.byIcon(AppIcons.lock.data), findsOneWidget);
    });

    testWidgets('Updates text controller and triggers onChanged', (tester) async {
      final controller = TextEditingController();
      String changedText = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              controller: controller,
              onChanged: (val) => changedText = val,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'hello@subsyra.com');
      await tester.pumpAndSettle();

      expect(controller.text, 'hello@subsyra.com');
      expect(changedText, 'hello@subsyra.com');
    });

    testWidgets('Validates input and displays validation error text', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: CustomTextField(
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Field cannot be empty';
                  return null;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Field cannot be empty'), findsNothing);

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('Field cannot be empty'), findsOneWidget);
    });

    testWidgets('Renders custom labelWidget when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              labelWidget: Row(
                children: [
                  Text('Custom Label'),
                  Icon(LucideIcons.info),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom Label'), findsOneWidget);
      expect(find.byIcon(LucideIcons.info), findsOneWidget);
    });
  });
}
