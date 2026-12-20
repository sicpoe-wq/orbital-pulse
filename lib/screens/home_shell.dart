import 'package:flutter/material.dart';

import '../models/news_item.dart';
import 'launches_screen.dart';
import 'news_section.dart';
import 'videos_screen.dart';

/// Bottom navigation: News (Elon · AI · Robotics · Space sub-tabs),
/// Launches, and Videos.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  NewsCategory _newsTopic = NewsCategory.elon;

  String get _label => switch (_index) {
        0 => 'News · ${_newsTopic.label}',
        1 => 'Launches',
        _ => 'Videos',
      };

  late final List<Widget> _pages = [
    NewsSection(
      onTopicChanged: (t) {
        if (mounted) setState(() => _newsTopic = t);
      },
    ),
    const LaunchesScreen(),
    const VideosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.rocket_launch_rounded,
              color: Theme.of(context).colorScheme.secondary,
              size: 22,
            ),
            const SizedBox(width: 10),
            const Text('OrbitalPulse'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                _label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white54,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.rocket_outlined),
            selectedIcon: Icon(Icons.rocket),
            label: 'Launches',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_display_outlined),
            selectedIcon: Icon(Icons.smart_display),
            label: 'Videos',
          ),
        ],
      ),
    );
  }
}
