import 'package:appwrite/models.dart' as models;
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/utils/constants.dart';

class SessionController extends GetxController {
  final Rxn<models.User> user = Rxn<models.User>();
  final RxBool loggingOut = false.obs;

  /// Returns true if a valid Appwrite session exists.
  Future<bool> loadUser() async {
    try {
      user.value = await GlobalVariables.acc.get();
      return true;
    } catch (_) {
      user.value = null;
      return false;
    }
  }

  Future<void> logout() async {
    loggingOut.value = true;
    try {
      await GlobalVariables.acc.deleteSession(sessionId: 'current');
      user.value = null;
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar(
        'Logout failed',
        'Please check your connection and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      loggingOut.value = false;
    }
  }
}
