import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:subsyra/presentation/splash/controllers/splash.controller.dart';
import 'package:subsyra/presentation/splash/splash.screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('SplashScreen & SplashController Clean Architecture Tests', () {
    test('SplashController initializes animation and provides responsive dimensions', () {
      final controller = SplashController();
      controller.onInit();

      expect(controller.scaleController, isNotNull);
      expect(controller.scaleAnimation, isNotNull);
      expect(controller.getLogoWidth(isMobile: true), 240.0);
      expect(controller.getLogoWidth(isMobile: false), 320.0);
      expect(SplashController.logoAsset, 'assets/logos/subsyra_full_logo_light.png');

      controller.onClose();
    });

    testWidgets('SplashScreen renders Scaffold, ScaleTransition and logo Image cleanly', (tester) async {
      final controller = Get.put(SplashController());

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 1024),
          builder: (context, child) => GetMaterialApp(
            home: const SplashScreen(),
            getPages: [
              GetPage(name: '/dashboard', page: () => const SizedBox()),
            ],
          ),
        ),
      );

      // Verify clean UI structure created by helper methods
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(Center), findsWidgets);
      expect(
        find.byWidgetPredicate(
          (w) => w is ScaleTransition && w.scale == controller.scaleAnimation,
        ),
        findsOneWidget,
      );
      expect(find.byType(Image), findsOneWidget);

      // Advance time to allow the 2400ms splash delay timer and animation to settle
      await tester.pump(const Duration(milliseconds: 2500));
    });
  });
}
