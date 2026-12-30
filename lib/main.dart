import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:test_app/app_routes/app_pages.dart';
import 'package:test_app/app_routes/app_routes.dart';
import 'package:test_app/login/view/login_page.dart';
import 'package:test_app/utils/constants.dart';
import 'package:test_app/utils/getClient.dart';
import 'pages/reddit_page.dart';
import 'pages/pubdev_page.dart';
import 'pages/youtube_page.dart';
import 'pages/medium_page.dart';
import 'pages/ai_interaction_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GlobalVariables.acc = CustomerAccount.account;
  runApp(FlutterExplorerApp());
}

class FlutterExplorerApp extends StatelessWidget {
  const FlutterExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      getPages: AppPages.routes,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    RedditPage(),
    PubDevPage(),
    YouTubePage(),
    MediumPage(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      Get.toNamed(AppRoutes.comingSoon);
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Flutter Explorer',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AIInteractionHomePage()),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(
          Icons.auto_awesome,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor:
            Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.reddit),
            label: 'Reddit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.developer_board),
            label: 'pub.dev',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle),
            label: 'YouTube',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: 'Medium',
          ),
        ],
      ),
    );
  }
}
