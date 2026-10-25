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

    testWidgets('Renders lined icons using AppIcons.email and AppIcons.lock', (tester) async {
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

      expect(find.byIcon(AppIcons.email), findsOneWidget);
      expect(find.byIcon(AppIcons.lock), findsOneWidget);
    });

    testWidgets('Renders FontAwesome icons using faEmail and faLock', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Email',
              prefixIconData: AppIcons.faEmail,
              suffixIconData: AppIcons.faLock,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FaIcon), findsNWidgets(2));
      expect(find.byIcon(AppIcons.faEmail.data), findsOneWidget);
      expect(find.byIcon(AppIcons.faLock.data), findsOneWidget);
    });

    testWidgets('Aligns prefix icon vertically centered and with proper margins', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(24),
              child: CustomTextField(
                label: 'Email',
                hintText: 'name@company.com',
                prefixIconData: AppIcons.email,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final inputFinder = find.byType(TextFormField);
      final iconFinder = find.byIcon(AppIcons.email);

      final inputRect = tester.getRect(inputFinder);
      final iconRect = tester.getRect(iconFinder);

      // Icon must be vertically centered in the input container
      expect(iconRect.center.dy, equals(inputRect.center.dy));
      // Icon must not hug the left edge
      expect(iconRect.left, greaterThan(inputRect.left));
      expect(iconRect.left - inputRect.left, greaterThanOrEqualTo(10.0));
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
