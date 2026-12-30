import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_pages.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/controllers/session_controller.dart';
import 'package:test_app/controllers/theme_controller.dart';
import 'package:test_app/utils/app_theme.dart';
import 'package:test_app/utils/constants.dart';
import 'package:test_app/utils/getClient.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GlobalVariables.acc = CustomerAccount.account;
  Get.put(SessionController(), permanent: true);
  final themeController = Get.put(ThemeController(), permanent: true);
  await themeController.load();
  runApp(const DevPulseApp());
}

class DevPulseApp extends StatelessWidget {
  const DevPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DevPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: Get.find<ThemeController>().mode.value,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
    );
  }
}
