import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/services/auth_service.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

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
  final TextEditingController twoFactorCodeController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = true.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString(null);

  // Two-factor authentication challenge state
  final RxBool isAwaitingTwoFactor = false.obs;
  final RxString twoFactorChallengeToken = ''.obs;
  final RxString twoFactorError = ''.obs;
  final RxBool isVerifyingTwoFactor = false.obs;

  // Email suggestions state
  final RxBool showEmailSuggestions = false.obs;
  final RxList<String> emailSuggestions = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    final saved = AppMethod.getSavedEmails();
    emailSuggestions.assignAll(saved);
    if (saved.isNotEmpty) {
      emailController.text = saved.first;
    }
    emailController.addListener(_onEmailInputChanged);
  }

  @override
  void onClose() {
    emailController.removeListener(_onEmailInputChanged);
    final email = emailController;
    final password = passwordController;
    final twoFactor = twoFactorCodeController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      email.dispose();
      password.dispose();
      twoFactor.dispose();
    });
    super.onClose();
  }

  void _onEmailInputChanged() {
    final query = emailController.text.trim().toLowerCase();
    final allSaved = AppMethod.getSavedEmails();
    if (query.isEmpty) {
      emailSuggestions.assignAll(allSaved);
      showEmailSuggestions.value = allSaved.isNotEmpty;
    } else {
      final filtered = allSaved
          .where((e) => e.toLowerCase().contains(query))
          .toList();
      emailSuggestions.assignAll(filtered);
      showEmailSuggestions.value =
          filtered.isNotEmpty && !filtered.contains(emailController.text.trim());
    }
  }

  void onEmailFieldTapped() {
    final allSaved = AppMethod.getSavedEmails();
    if (allSaved.isNotEmpty) {
      final query = emailController.text.trim().toLowerCase();
      if (query.isEmpty) {
        emailSuggestions.assignAll(allSaved);
      } else {
        final filtered = allSaved
            .where((e) => e.toLowerCase().contains(query))
            .toList();
        emailSuggestions.assignAll(filtered.isNotEmpty ? filtered : allSaved);
      }
      showEmailSuggestions.value = emailSuggestions.isNotEmpty;
    }
  }

  void selectEmailSuggestion(String email) {
    emailController.text = email;
    emailController.selection = TextSelection.fromPosition(
      TextPosition(offset: email.length),
    );
    showEmailSuggestions.value = false;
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
    showEmailSuggestions.value = false;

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
        final loginData = response.data!;
        if (loginData.requires2fa &&
            (loginData.challengeToken?.isNotEmpty ?? false)) {
          twoFactorChallengeToken.value = loginData.challengeToken!;
          twoFactorCodeController.clear();
          twoFactorError.value = '';
          isAwaitingTwoFactor.value = true;
          return;
        }

        await _completeLogin(loginData.user);
      } else {
        final errorMsg = response.message ?? 'Login failed. Please try again.';
        errorMessage.value = errorMsg;
        CustomSnackbar.showFailure(
          title: 'Login Failed',
          message: errorMsg,
        );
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
      CustomSnackbar.showFailure(
        title: 'Authentication Error',
        message: msg,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void cancelTwoFactorChallenge() {
    isAwaitingTwoFactor.value = false;
    twoFactorChallengeToken.value = '';
    twoFactorError.value = '';
  }

  /// Completes 2FA sign-in via POST /api/users/login/2fa.
  Future<void> submitTwoFactorCode() async {
    final code = twoFactorCodeController.text.trim();
    if (code.isEmpty) {
      twoFactorError.value = 'Enter your 6-digit code or a recovery code.';
      return;
    }

    isVerifyingTwoFactor.value = true;
    twoFactorError.value = '';
    try {
      final res = await _authService.verifyLoginTwoFactor(
        challengeToken: twoFactorChallengeToken.value,
        code: code,
      );
      if (res.success && res.data != null) {
        isAwaitingTwoFactor.value = false;
        await _completeLogin(res.data!.user);
      } else {
        twoFactorError.value =
            res.message ?? 'Invalid verification or recovery code.';
      }
    } finally {
      isVerifyingTwoFactor.value = false;
    }
  }

  Future<void> _completeLogin(dynamic user) async {
    if (rememberMe.value) {
      await AppMethod.saveLoginEmail(emailController.text.trim());
    }

    if (Get.isRegistered<GlobalController>()) {
      await GlobalController.to.syncCurrentUser(user);
    }

    CustomSnackbar.showSuccess(
      title: 'Login Successful',
      message: 'Welcome back, ${user.fullName}!',
    );

    Get.offAllNamed(AppPermissions.homeRouteFor(user.role));
  }
}
