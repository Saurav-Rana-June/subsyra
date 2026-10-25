import 'package:get/get.dart';
import 'package:subsyra/presentation/splash/controllers/splash.controller.dart';

/// Lazy controller binding for Splash route.
class SplashControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(() => SplashController());
  }
}
