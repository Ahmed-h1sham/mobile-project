import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final Widget navigationShell;

  static const _tabs = [
    ('/explore', Icons.explore_outlined, 'Explore'),
    ('/map', Icons.map_outlined, 'Map'),
    ('/add-place', Icons.add_circle_outline_rounded, 'Add Place'),
    ('/messages', Icons.chat_bubble_outline_rounded, 'Chat'),
    ('/profile', Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _tabs.indexWhere((tab) => location.startsWith(tab.$1));

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex < 0 ? 0 : currentIndex,
        onDestinationSelected: (index) => context.go(_tabs[index].$1),
        destinations: _tabs
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.$2),
                label: tab.$3,
              ),
            )
            .toList(),
      ),
    );
  }
}
