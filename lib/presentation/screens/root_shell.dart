import 'package:flutter/material.dart';
import '../widgets/nav/bottom_nav.dart';
import 'tabs/map_tab.dart';
import './tabs/profile_page.dart'; // <-- add your real page(s) as you build them
// import '../wallet_page.dart';
// import '../shop_page.dart';
// import '../buzz_page.dart';
// import '../trips_page.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int index = 0;

  late final List<Widget> tabs = [
    const MapTab(),
    const _Placeholder(label: 'Wallet'), // replace when ready
    const _Placeholder(label: 'Shop'),
    const _Placeholder(label: 'Buzz'),
    const _Placeholder(label: 'Trips'),
    const ProfilePage(),                 // <-- real Profile screen
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(               // preserves each tab’s state
        index: index,
        children: tabs,
      ),
      bottomNavigationBar: CharzoBottomNav(
        index: index,
        onTap: (i) => setState(() => index = i),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String label;
  const _Placeholder({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(label, style: const TextStyle(fontSize: 22)),
    );
  }
}
