import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/app_scale.dart';
import 'package:subsyra/presentation/splash/controllers/splash.controller.dart';

/// Branded Splash Screen for Subsyra Web Portal.
///
/// Features an optimized hardware-accelerated breathing scale animation
/// (`ScaleTransition`) that smoothly enlarges the logo and returns it to normal size.
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  static const String primaryLogoAsset =
      'assests/logos/subsyra_full_logo light.png';
  static const String fallbackLogoAsset =
      'assets/logos/subsyra_full_logo_light.png';

  @override
  Widget build(BuildContext context) {
    // Registers media query listener for browser resize triggers
    MediaQuery.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ScaleTransition(
            scale: controller.scaleAnimation,
            child: Image.asset(
              primaryLogoAsset,
              width: AppScale.isMobile ? 240 : 320,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  fallbackLogoAsset,
                  width: AppScale.isMobile ? 240 : 320,
                  fit: BoxFit.contain,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
