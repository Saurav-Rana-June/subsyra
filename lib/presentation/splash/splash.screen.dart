import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/app_scale.dart';
import 'package:subsyra/presentation/splash/controllers/splash.controller.dart';

/// Branded Splash Screen for Subsyra Web Portal.
///
/// Contains purely UI composition divided into focused, reusable helper methods.
/// All animation, sizing calculations, and navigation business logic are encapsulated
/// in [SplashController].
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  /// Backwards-compatible alias for the primary logo asset path
  static const String primaryLogoAsset = SplashController.logoAsset;

  @override
  Widget build(BuildContext context) {
    // Listen to media query for responsive layout recalculations
    final isMobile = AppScale.isMobile;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _buildBody(context, isMobile: isMobile),
    );
  }

  /// Builds the safe, centered splash container
  Widget _buildBody(BuildContext context, {required bool isMobile}) {
    return SafeArea(
      child: Center(
        child: _buildAnimatedLogo(context, isMobile: isMobile),
      ),
    );
  }

  /// Wraps the logo in the breathing ScaleTransition animation driven by controller
  Widget _buildAnimatedLogo(BuildContext context, {required bool isMobile}) {
    return ScaleTransition(
      scale: controller.scaleAnimation,
      child: _buildLogoImage(context, isMobile: isMobile),
    );
  }

  /// Renders the branded Subsyra logo image with responsive dimensions
  Widget _buildLogoImage(BuildContext context, {required bool isMobile}) {
    return Image.asset(
      SplashController.logoAsset,
      width: controller.getLogoWidth(isMobile: isMobile),
      fit: BoxFit.contain,
    );
  }
}
