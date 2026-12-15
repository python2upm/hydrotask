import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //Track active navtab. P/S: 0: Today, 1: History, 2: Settings and Profile. Also Guarantee start at Today tab
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      //Create flat clean top bar
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FB),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.water_drop_rounded, color: Color(0xFF0A58F6), size: 26),
            SizedBox(width: 8),
            Text(
              'HydroTrack',
              style: TextStyle(
                color: Color(0xFF0F172a),
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(child: _buildCurrentTab()),
      //Bottom Navi Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE7F0FF),
        //When user tap tab, it update selectingIndex in the setState then Flutter switch body
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        //Define 3 main tabs
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(
              Icons.water_drop_rounded,
              color: Color(0xFF0A58F6),
            ),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFF00A58F6),
            ),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(
              Icons.settings_rounded,
              color: Color(0xFF00A58F6),
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  //Bottom Navigation Tab using Switch Case
  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 0:
        return const Center(child: Text('Today Hydration Dashboard'));
      case 1:
        return const Center(child: Text('History'));
      case 2:
        return const Center(child: Text('Settings'));
      default:
        return const SizedBox.shrink();
    }
  }
}
