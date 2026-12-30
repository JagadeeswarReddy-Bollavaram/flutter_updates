import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/controllers/session_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final hasSession = await Get.find<SessionController>().loadUser();
    Get.offAllNamed(hasSession ? AppRoutes.home : AppRoutes.homePage);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monitor_heart_outlined, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'DevPulse',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
