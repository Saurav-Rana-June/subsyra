import 'package:get/get.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';

/// Lazy controller binding for Dashboard route.
class DashboardControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}
