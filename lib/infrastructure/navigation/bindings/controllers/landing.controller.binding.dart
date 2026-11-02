import 'package:get/get.dart';
import 'package:subsyra/presentation/customers/controllers/customer_details.controller.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/payment/controllers/payment.controller.dart';
import 'package:subsyra/presentation/analytics/controllers/analytics.controller.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/add_subscription.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';

/// Controller binding for Landing App Shell route.
class LandingControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LandingController>(() => LandingController());
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<SubscriptionsController>(() => SubscriptionsController());
    Get.lazyPut<AddSubscriptionController>(() => AddSubscriptionController());
    Get.lazyPut<SubscriptionDetailsController>(
      () => SubscriptionDetailsController(),
    );
    Get.lazyPut<PlanPricingController>(() => PlanPricingController());
    Get.lazyPut<CustomersController>(() => CustomersController());
    Get.lazyPut<CustomerDetailsController>(() => CustomerDetailsController());
    Get.lazyPut<InvoicesController>(() => InvoicesController());
    Get.lazyPut<PaymentController>(() => PaymentController());
    Get.lazyPut<AnalyticsController>(() => AnalyticsController());
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
