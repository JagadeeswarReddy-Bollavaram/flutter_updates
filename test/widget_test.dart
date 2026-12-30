import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_app/controllers/theme_controller.dart';
import 'package:test_app/login/controller/login_controller.dart';
import 'package:test_app/login/view/login_page.dart';
import 'package:test_app/utils/validators.dart';

void main() {
  tearDown(Get.reset);

  group('validators', () {
    test('validateEmail', () {
      expect(validateEmail(null), isNotNull);
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('not-an-email'), isNotNull);
      expect(validateEmail('user@example.com'), isNull);
    });
  });

  group('ThemeController', () {
    test('persists and restores theme mode', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
      final controller = ThemeController();
      await controller.load();
      expect(controller.mode.value, ThemeMode.dark);
    });

    test('defaults to system when nothing saved', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeController();
      await controller.load();
      expect(controller.mode.value, ThemeMode.system);
    });
  });

  group('LoginPage', () {
    testWidgets('blocks submit on invalid email', (tester) async {
      Get.put(LoginController());
      await tester.pumpWidget(const GetMaterialApp(home: LoginPage()));

      await tester.enterText(find.byType(TextFormField).first, 'bad-email');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Validator error appears; no navigation, no loading spinner.
      expect(find.text('Pls enter valid email Id'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
