import 'package:get/get.dart';
import 'package:subsyra/presentation/subscriptions/controllers/add_subscription.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';

/// Lazy controller binding for Subscriptions route.
class SubscriptionsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionsController>(() => SubscriptionsController());
    Get.lazyPut<AddSubscriptionController>(() => AddSubscriptionController());
    Get.lazyPut<SubscriptionDetailsController>(
      () => SubscriptionDetailsController(),
    );
  }
}
