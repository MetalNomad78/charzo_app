import 'package:flutter/material.dart';

class CharzoBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const CharzoBottomNav({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: onTap,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Map'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
        NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Shop'),
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Buzz'),
        NavigationDestination(icon: Icon(Icons.route_outlined), label: 'Trips'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}
