import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/controllers/session_controller.dart';
import 'package:test_app/controllers/theme_controller.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    final themeController = Get.find<ThemeController>();
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Obx(() {
              final user = session.user.value;
              return UserAccountsDrawerHeader(
                margin: EdgeInsets.zero,
                decoration: BoxDecoration(color: scheme.primaryContainer),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: scheme.primary,
                  child: Text(
                    (user?.name.isNotEmpty ?? false)
                        ? user!.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(fontSize: 24, color: scheme.onPrimary),
                  ),
                ),
                accountName: Text(
                  user?.name ?? '',
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
                accountEmail: Text(
                  user?.email ?? '',
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
              );
            }),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _tile(Icons.newspaper, 'News', AppRoutes.news),
                  _tile(Icons.work_outline, 'Jobs', AppRoutes.jobs),
                  _tile(Icons.forum_outlined, 'Discussions',
                      AppRoutes.discussions),
                  _tile(Icons.rss_feed, 'Blogs', AppRoutes.blogs),
                  const Divider(),
                  _tile(Icons.person_outline, 'Edit Profile',
                      AppRoutes.profile),
                  Obx(
                    () => SwitchListTile(
                      secondary: Icon(
                        themeController.mode.value == ThemeMode.dark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                      ),
                      title: const Text('Dark mode'),
                      value: themeController.mode.value == ThemeMode.dark ||
                          (themeController.mode.value == ThemeMode.system &&
                              MediaQuery.platformBrightnessOf(context) ==
                                  Brightness.dark),
                      onChanged: (dark) => themeController
                          .setMode(dark ? ThemeMode.dark : ThemeMode.light),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Obx(
              () => ListTile(
                leading: session.loggingOut.value
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: session.loggingOut.value
                    ? null
                    : () => _confirmLogout(context, session),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String label, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Get.back(); // close drawer
        Get.toNamed(route);
      },
    );
  }

  void _confirmLogout(BuildContext context, SessionController session) {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Get.back();
              session.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
