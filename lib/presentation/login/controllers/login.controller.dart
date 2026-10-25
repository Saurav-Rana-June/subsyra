import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Controller handling local presentation state for the Login screen.
///
/// NOTE: API implementation is intentionally omitted per instruction.
class LoginController extends GetxController {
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
