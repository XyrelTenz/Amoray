import 'package:flutter/material.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/core/routing/app_routes.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(context),
        onDestinationSelected: (index) => context.go(_pathForIndex(index)),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Gallery',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note),
            label: 'Music',
          ),
        ],
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (path.startsWith(AppRoutes.addPath)) return 1;
    if (path.startsWith(AppRoutes.musicPath)) return 2;
    return 0;
  }

  String _pathForIndex(int index) {
    switch (index) {
      case 1:
        return AppRoutes.addPath;
      case 2:
        return AppRoutes.musicPath;
      case 0:
      default:
        return AppRoutes.galleryPath;
    }
  }
}
