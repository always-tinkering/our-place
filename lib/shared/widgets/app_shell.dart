import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/theme/app_theme.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const AppShell({super.key, required this.child, required this.currentIndex});

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/gratitude');
      case 2:
        context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (i) => _onTap(context, i),
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.amber,
          unselectedItemColor: AppColors.textMuted,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: AppTextStyles.mono(
            fontSize: 9,
            color: AppColors.amber,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: AppTextStyles.mono(
            fontSize: 9,
            color: AppColors.textMuted,
          ),
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.timeline_outlined, size: 20),
              activeIcon: Icon(Icons.timeline, size: 20),
              label: 'Timeline',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline, size: 20),
              activeIcon: Icon(Icons.favorite, size: 20),
              label: 'Gratitude',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined, size: 20),
              activeIcon: Icon(Icons.settings, size: 20),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
