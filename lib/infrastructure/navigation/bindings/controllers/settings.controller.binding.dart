import 'package:get/get.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';

/// Dependency injection binding for [SettingsController].
class SettingsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}

