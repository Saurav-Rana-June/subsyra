import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/services/auth_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';

/// Data model representing a progress metric column in the login showcase.
class ShowcaseMetricItem {
  final String label;
  final double fillPercent;

  const ShowcaseMetricItem({required this.label, required this.fillPercent});
}

/// Controller handling state, form validation, and real authentication API calls for [LoginScreen].
class LoginController extends GetxController {
  final AuthService _authService = AuthService();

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
  final RxnString errorMessage = RxnString(null);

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

  /// Submits the login form and authenticates with POST /api/users/login
  Future<void> onLoginPressed() async {
    errorMessage.value = null;

    if (formKey.currentState == null || !formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      final response = await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (response.success && response.data != null) {
        if (Get.isRegistered<GlobalController>()) {
          final gc = GlobalController.to;
          gc.isAuthenticated.value = true;
          gc.currentUser.value = response.data!.user;
          currentRole = response.data!.user.role;
        }

        Get.snackbar(
          'Login Successful',
          'Welcome back, ${response.data!.user.fullName}!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
        );

        Get.offAllNamed(Routes.dashboard);
      } else {
        errorMessage.value = response.message ?? 'Login failed. Please try again.';
      }
    } catch (e) {
      String msg = 'Invalid email or password. Please verify your credentials.';
      if (e is DioException) {
        final resData = e.response?.data;
        if (resData is Map<String, dynamic> && resData['message'] != null) {
          msg = resData['message'].toString();
        } else if (e.message != null && e.message!.isNotEmpty) {
          msg = e.message!;
        }
      }
      errorMessage.value = msg;
    } finally {
      isLoading.value = false;
    }
  }
}
