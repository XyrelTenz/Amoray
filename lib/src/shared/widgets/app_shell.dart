import 'package:flutter/material.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/src/core/routing/app_routes.dart';
import 'package:amoray/src/core/theme/app_theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SizedBox.expand(child: child),
      bottomNavigationBar: _FloatingTabBar(
        selectedIndex: _selectedIndex(context),
        onDestinationSelected: (index) => context.go(_pathForIndex(index)),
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

class _FloatingTabBar extends StatelessWidget {
  const _FloatingTabBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: bottomInset + 88,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 12),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SizedBox(
              height: 76,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 64,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.8),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.text.withValues(alpha: 0.08),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TabItem(
                              icon: Icons.photo_library_outlined,
                              selectedIcon: Icons.photo_library,
                              label: 'Gallery',
                              isSelected: selectedIndex == 0,
                              onTap: () => onDestinationSelected(0),
                            ),
                          ),
                          const SizedBox(width: 78),
                          Expanded(
                            child: _TabItem(
                              icon: Icons.music_note_outlined,
                              selectedIcon: Icons.music_note,
                              label: 'Music',
                              isSelected: selectedIndex == 2,
                              onTap: () => onDestinationSelected(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: _AddAction(
                        onPressed: () => onDestinationSelected(1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.mutedText;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isSelected ? selectedIcon : icon, size: 20, color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddAction extends StatelessWidget {
  const _AddAction({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Add',
      child: Semantics(
        button: true,
        label: 'Add',
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 5,
          shadowColor: AppColors.text.withValues(alpha: 0.2),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: const Icon(Icons.add, size: 30, color: AppColors.text),
            ),
          ),
        ),
      ),
    );
  }
}
