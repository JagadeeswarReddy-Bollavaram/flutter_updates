import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/commonWidgets/filledButton.dart';
import 'package:test_app/commonWidgets/textfield.dart';
import 'package:test_app/login/controller/login_controller.dart';
import 'package:test_app/utils/validators.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return Form(
            key: controller.formKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Welcome',
                            style: TextStyle(
                              fontSize: 32,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 50),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: AppTextField(
                              controller: controller.emailController,
                              validation: validateEmail,
                              hintText: 'email',
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: AppTextField(
                              controller: controller.passCodeController,
                              icon: true,
                              obscureText: true,
                              hintText: 'passCode',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      TextButton(
                        onPressed: () => Get.toNamed(AppRoutes.signup),
                        child: const Text(
                          'Sign UP',
                          style:
                              TextStyle(fontSize: 16, color: Colors.blueAccent),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: AppFilledButton(
                          onPressed: controller.login,
                          label: 'Login',
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
