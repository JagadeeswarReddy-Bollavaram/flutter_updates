import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/controllers/session_controller.dart';
import 'package:test_app/utils/constants.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passCodeController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final RxBool loading = false.obs;

  Future<void> login() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    try {
      await GlobalVariables.acc.createEmailPasswordSession(
        email: emailController.text.trim(),
        password: passCodeController.text,
      );
      await Get.find<SessionController>().loadUser();
      Get.offAllNamed(AppRoutes.home);
    } catch (_) {
      Get.snackbar(
        'Login failed',
        'Invalid credentials. Please check the email and password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passCodeController.dispose();
    super.onClose();
  }
}

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController());
  }
}
