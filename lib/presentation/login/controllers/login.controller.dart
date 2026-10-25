import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Data model representing a progress metric column in the login showcase.
class ShowcaseMetricItem {
  final String label;
  final double fillPercent;

  const ShowcaseMetricItem({
    required this.label,
    required this.fillPercent,
  });
}

/// Controller handling state, form validation, and actions for [LoginScreen].
class LoginController extends GetxController {
  // Brand Logo Assets
  static const String svgLogoAsset = 'assets/logos/subsyra_full_ logo.svg';
  static const String pngLogoAsset = 'assets/logos/subsyra_full_logo_light.png';

  // Showcase Data
  static const List<ShowcaseMetricItem> showcaseMetrics = [
    ShowcaseMetricItem(label: 'Active', fillPercent: 0.85),
    ShowcaseMetricItem(label: 'Renewals', fillPercent: 0.55),
    ShowcaseMetricItem(label: 'Paid', fillPercent: 0.75),
    ShowcaseMetricItem(label: 'Churn', fillPercent: 0.12),
  ];

  static const List<String> pillTags = [
    'Subscriptions',
    'Plans & Pricing',
    'Invoicing',
    'Revenue Analytics',
  ];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = true.obs;
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    final email = emailController;
    final password = passwordController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      email.dispose();
      password.dispose();
    });
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  /// Validates the email address input
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validates the password input
  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// UI-only demo submit handler (No API calls per instructions)
  void onLoginPressed() {
    if (formKey.currentState?.validate() ?? false) {
      isLoading.value = true;
      Future.delayed(const Duration(milliseconds: 600), () {
        isLoading.value = false;
        AppMethod.setUserToken('demo_token');
        Get.offAllNamed(Routes.dashboard);
      });
    }
  }
}
