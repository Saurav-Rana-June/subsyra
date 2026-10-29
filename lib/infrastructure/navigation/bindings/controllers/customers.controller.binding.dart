import 'package:get/get.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';

class CustomersControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomersController>(() => CustomersController());
  }
}

