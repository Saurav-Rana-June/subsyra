import 'package:get/get.dart';
import 'package:logger/logger.dart';

/// Controller managing dashboard portal state.
class DashboardController extends GetxController {
  final Logger logger = Logger();

  final RxBool isLoading = false.obs;
  final RxString selectedPeriod = 'Last 30 Days'.obs;
  final RxInt selectedNavIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    logger.i('DashboardController initialized');
  }
}
