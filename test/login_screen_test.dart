import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';
import 'package:subsyra/presentation/login/login.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (MethodCall methodCall) async => '.',
  );

  setUp(() {
    Get.reset();
    Get.put<LoginController>(LoginController());
  });

  tearDown(() {
    Get.reset();
  });

  group('LoginScreen Widget Tests', () {
    testWidgets('Renders all desktop UI elements matching reference screenshot', (tester) async {
      // Set desktop window resolution
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 1024),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => const GetMaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Left Form elements
      expect(find.text('Welcome back'), findsOneWidget);
      expect(
        find.text('Log in with your email and password to continue to your dashboard.'),
        findsOneWidget,
      );
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Remember me'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text("Don't have an account? "), findsOneWidget);
      expect(find.text('Request access'), findsOneWidget);
      expect(find.text('© 2026 Subsyra. All rights reserved.'), findsOneWidget);

      // Verify Right Showcase elements
      expect(find.text('Subscriptions, plans and\nrecurring billing in one place.'), findsOneWidget);
      expect(
        find.text("See what's active, what's renewing and recurring revenue, without leaving your dashboard."),
        findsOneWidget,
      );
      expect(find.text('Subscription Performance'), findsOneWidget);
      expect(find.text('Last 30 Days'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Renewals'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Churn'), findsOneWidget);

      // Verify Pill Tags
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Plans & Pricing'), findsOneWidget);
      expect(find.text('Invoicing'), findsOneWidget);
      expect(find.text('Revenue Analytics'), findsOneWidget);
    });

    testWidgets('Renders mobile layout without errors or overflow', (tester) async {
      // Set mobile resolution
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => const GetMaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('Subscription Performance'), findsOneWidget);
    });
  });
}
