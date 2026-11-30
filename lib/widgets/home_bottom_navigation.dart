import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../l10n/app_text.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    required this.currentIndex,
    required this.onTabSelected,
    this.showShop = true,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  /// False in offline mode: the Shop needs internet, so its tab is hidden.
  final bool showShop;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: NavigationBar(
        // The Shop is the last tab, so hiding it keeps Home and Scan where
        // they are.
        selectedIndex: showShop ? currentIndex : currentIndex.clamp(0, 1),
        onDestinationSelected: onTabSelected,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: tr('Home'),
          ),
          NavigationDestination(
            icon: Icon(Icons.center_focus_weak),
            selectedIcon: Icon(Icons.center_focus_strong),
            label: tr('Scan'),
          ),
          if (showShop)
            NavigationDestination(
              key: ValueKey('nav-shop'),
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: tr('Shop'),
            ),
        ],
      ),
    );
  }
}
