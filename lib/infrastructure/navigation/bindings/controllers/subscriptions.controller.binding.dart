import 'package:get/get.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';

/// Lazy controller binding for Subscriptions route.
class SubscriptionsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionsController>(() => SubscriptionsController());
  }
}
