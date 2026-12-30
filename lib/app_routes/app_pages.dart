import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/login/controller/login_controller.dart';
import 'package:test_app/login/view/login_page.dart';
import 'package:test_app/pages/blogs/blogs_page.dart';
import 'package:test_app/pages/discussions/discussions_page.dart';
import 'package:test_app/pages/home_page.dart';
import 'package:test_app/pages/jobs/jobs_page.dart';
import 'package:test_app/pages/news/news_page.dart';
import 'package:test_app/pages/profile/profile_page.dart';
import 'package:test_app/pages/splash_page.dart';
import 'package:test_app/signup/binding/signup_binding.dart';
import 'package:test_app/signup/views/signup_page.dart';

class AppPages {
  static List<GetPage> routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => SignupPage(),
      binding: SignupBinding(),
    ),
    GetPage(name: AppRoutes.home, page: () => const HomePage()),
    GetPage(name: AppRoutes.news, page: () => const NewsPage()),
    GetPage(name: AppRoutes.jobs, page: () => const JobsPage()),
    GetPage(
        name: AppRoutes.discussions, page: () => const DiscussionsPage()),
    GetPage(name: AppRoutes.blogs, page: () => const BlogsPage()),
    GetPage(name: AppRoutes.profile, page: () => const ProfilePage()),
  ];
}
