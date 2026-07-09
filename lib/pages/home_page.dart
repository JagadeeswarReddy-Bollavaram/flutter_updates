import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app/commonWidgets/app_drawer.dart';
import 'package:test_app/pages/ai_interaction/binding/ai_interaction_binding.dart';
import 'package:test_app/pages/ai_interaction_page.dart';
import 'package:test_app/pages/medium_page.dart';
import 'package:test_app/pages/pubdev_page.dart';
import 'package:test_app/pages/reddit_page.dart';
import 'package:test_app/pages/youtube_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Tab order = API stability order: pub.dev > Reddit > YouTube > Medium.
  static const List<Widget> _pages = [
    PubDevPage(),
    RedditPage(),
    YouTubePage(),
    MediumPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'DevPulse',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      body: _pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(
          () => const AIInteractionHomePage(),
          binding: AIInteractionBinding(),
        ),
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
            icon: Icon(Icons.developer_board),
            label: 'pub.dev',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.reddit),
            label: 'Reddit',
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
