import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'provider_home_screen.dart';
import 'provider_profile_screen.dart';

class ProviderMainScreen extends ConsumerStatefulWidget {
  const ProviderMainScreen({super.key});

  @override
  ConsumerState<ProviderMainScreen> createState() => _ProviderMainScreenState();
}

class _ProviderMainScreenState extends ConsumerState<ProviderMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    ProviderHomeScreen(),
    ProviderProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
