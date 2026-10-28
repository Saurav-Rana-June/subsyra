import 'package:get/get.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';

/// Lazy controller binding for Plans & Pricing route.
class PlanPricingControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlanPricingController>(() => PlanPricingController());
  }
}
