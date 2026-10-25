import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Controller for the initial Splash screen.
///
/// Controls the optimized breathing scale animation and navigation timer.
class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final AnimationController scaleController;
  late final Animation<double> scaleAnimation;

  @override
  void onInit() {
    super.onInit();
    _initAnimation();
    _startNavigationTimer();
  }

  void _initAnimation() {
    scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Smooth breathing sequence: grows slowly to 1.10x, then returns to 1.0x
    scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.10)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.10, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50.0,
      ),
    ]).animate(scaleController);

    scaleController.forward();
  }

  Future<void> _startNavigationTimer() async {
    // Keep splash visible for 2.4s to let the full breathing animation cycle complete
    await Future.delayed(const Duration(milliseconds: 2400));

    // Check if user is already authenticated
    if (AppMethod.hasToken()) {
      Get.offAllNamed(Routes.dashboard);
    } else {
      Get.offAllNamed(Routes.login);
    }
  }

  @override
  void onClose() {
    scaleController.dispose();
    super.onClose();
  }
}
