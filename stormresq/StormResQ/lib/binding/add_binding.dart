import 'package:stormresq/viewmodel/auth_controller.dart';
import 'package:stormresq/viewmodel/rescue_controller.dart';
import 'package:get/get.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments ?? {};
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments ?? {};
    Get.lazyPut<RescueController>(() => RescueController(), fenix: true);
  }
}