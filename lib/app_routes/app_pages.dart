import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/coming_soon/views/coming_soon_page.dart';
import 'package:test_app/error/views/error_page.dart';
import 'package:test_app/signup/views/signup_page.dart';

class AppPages {
  static List<GetPage> routes = [
    GetPage(name: AppRoutes.signup, page: () => SignupPage()),
    GetPage(name: AppRoutes.comingSoon, page: () => const ComingSoonPage()),
    GetPage(name: AppRoutes.error, page: () => const ErrorPage()),
  ];
}
