import 'package:appwrite/appwrite.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../commonWidgets/filledButton.dart';
import '../../commonWidgets/textfield.dart';
import '../../controllers/session_controller.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class ProfileController extends GetxController {
  final session = Get.find<SessionController>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final emailPasswordController = TextEditingController();
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  final RxBool saving = false.obs;

  @override
  void onInit() {
    super.onInit();
    nameController.text = session.user.value?.name ?? '';
    emailController.text = session.user.value?.email ?? '';
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    saving.value = true;
    try {
      await action();
      await session.loadUser();
      Get.snackbar('Done', success, snackPosition: SnackPosition.BOTTOM);
    } on AppwriteException catch (e) {
      Get.snackbar(
        'Update failed',
        e.code == 401
            ? 'Wrong password. Please try again.'
            : e.message ?? 'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } catch (_) {
      Get.snackbar(
        'Update failed',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      saving.value = false;
    }
  }

  Future<void> saveName() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar('Invalid name', 'Name cannot be empty',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    await _run(
      () => GlobalVariables.acc.updateName(name: name),
      'Name updated',
    );
  }

  Future<void> saveEmail() async {
    final email = emailController.text.trim();
    final emailError = validateEmail(email);
    if (emailError != null) {
      Get.snackbar('Invalid email', emailError,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (emailPasswordController.text.isEmpty) {
      Get.snackbar('Password required',
          'Enter your current password to change email',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    await _run(
      () => GlobalVariables.acc.updateEmail(
        email: email,
        password: emailPasswordController.text,
      ),
      'Email updated',
    );
    emailPasswordController.clear();
  }

  Future<void> savePassword() async {
    if (oldPasswordController.text.isEmpty ||
        newPasswordController.text.length < 8) {
      Get.snackbar('Invalid password',
          'New password must be at least 8 characters',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    await _run(
      () => GlobalVariables.acc.updatePassword(
        password: newPasswordController.text,
        oldPassword: oldPasswordController.text,
      ),
      'Password updated',
    );
    oldPasswordController.clear();
    newPasswordController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    emailPasswordController.dispose();
    oldPasswordController.dispose();
    newPasswordController.dispose();
    super.onClose();
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Obx(
        () => AbsorbPointer(
          absorbing: controller.saving.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Name', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller.nameController,
                  hintText: 'Your name',
                ),
                const SizedBox(height: 12),
                AppFilledButton(
                  onPressed: controller.saveName,
                  label: 'Save Name',
                ),
                const Divider(height: 40),
                Text('Email', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller.emailController,
                  hintText: 'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller.emailPasswordController,
                  hintText: 'Current password',
                  obscureText: true,
                  icon: true,
                ),
                const SizedBox(height: 12),
                AppFilledButton(
                  onPressed: controller.saveEmail,
                  label: 'Save Email',
                ),
                const Divider(height: 40),
                Text('Change Password',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller.oldPasswordController,
                  hintText: 'Current password',
                  obscureText: true,
                  icon: true,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: controller.newPasswordController,
                  hintText: 'New password (min 8 chars)',
                  obscureText: true,
                  icon: true,
                ),
                const SizedBox(height: 12),
                AppFilledButton(
                  onPressed: controller.savePassword,
                  label: 'Save Password',
                ),
                if (controller.saving.value) ...[
                  const SizedBox(height: 20),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
