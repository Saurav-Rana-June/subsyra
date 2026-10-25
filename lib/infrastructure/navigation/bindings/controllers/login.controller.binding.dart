import 'package:get/get.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';

/// Lazy controller binding for Login route.
class LoginControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
