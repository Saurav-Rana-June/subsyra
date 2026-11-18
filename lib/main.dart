import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/navigation/navigation.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/testing/app_tests.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize persistent local storage (GetStorage)
  await GetStorage.init();

  // Register app-wide singleton services
  Get.put(GlobalController(), permanent: true);

  // Register functional test suites for ScenarioKit live in-app testing
  registerAppFunctionalTests();

  runApp(const SubsyraApp());
}

/// Root Application Widget configured with responsive ScreenUtilInit and GetMaterialApp.
class SubsyraApp extends StatelessWidget {
  const SubsyraApp({
    super.key,
    this.initialRoute = Routes.splash,
  });

  /// Configurable initial route (defaults to [Routes.splash] in production;
  /// can be set to [Routes.login] for widget tests).
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Standard desktop web canvas reference (1440 x 1024)
      designSize: const Size(1440, 1024),
      minTextAdapt: true,
      splitScreenMode: true,
      // Vital for dynamic desktop browser window resizing!
      rebuildFactor: RebuildFactors.change,
      builder: (context, child) {
        final GlobalController globalController = Get.find<GlobalController>();

        return Obx(() {
          return GetMaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,

            // Navigation & Routing
            initialRoute: initialRoute,
            getPages: Nav.routes,

            // Theme Configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: globalController.isDarkMode.value
                ? ThemeMode.dark
                : ThemeMode.light,

            // Smooth cross-platform web scroll behavior (Mouse + Touch drag support)
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.mouse,
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.unknown,
              },
            ),
          );
        });
      },
    );
  }
}
