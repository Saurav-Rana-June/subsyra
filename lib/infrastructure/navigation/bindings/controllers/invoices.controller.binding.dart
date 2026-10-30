import 'package:get/get.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';

class InvoicesControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InvoicesController>(() => InvoicesController());
  }
}

