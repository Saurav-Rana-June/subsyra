import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Controller managing business logic, animation lifecycle, and navigation for [SplashScreen].
class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  /// Primary brand logo asset path
  static const String logoAsset = 'assets/logos/subsyra_full_logo_light.png';

  /// Breathing animation configuration
  static const Duration animationDuration = Duration(milliseconds: 2000);

  /// Total duration the splash screen remains visible before navigating
  static const Duration splashDelay = Duration(milliseconds: 2400);

  late final AnimationController scaleController;
  late final Animation<double> scaleAnimation;

  @override
  void onInit() {
    super.onInit();
    _initAnimation();
    _startNavigationTimer();
  }

  /// Initializes the hardware-accelerated breathing scale animation
  void _initAnimation() {
    scaleController = AnimationController(
      vsync: this,
      duration: animationDuration,
    );

    // Smooth breathing sequence: grows slowly to 1.10x, then returns to 1.0x
    scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.10,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.10,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50.0,
      ),
    ]).animate(scaleController);

    scaleController.forward();
  }

  /// Starts the delay timer before transitioning to the landing view
  Future<void> _startNavigationTimer() async {
    await Future.delayed(splashDelay);
    navigateToDestination();
  }

  /// Resolves and performs route transition
  void navigateToDestination() {
    Get.offAllNamed(Routes.login);
  }

  /// Calculates responsive logo width based on viewport breakpoint
  double getLogoWidth({required bool isMobile}) {
    return isMobile ? 240.0 : 320.0;
  }

  @override
  void onClose() {
    scaleController.dispose();
    super.onClose();
  }
}
