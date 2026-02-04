import 'package:flutter/material.dart';
import '../pages/activity.dart';
import '../pages/home.dart';
import '../pages/overview.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

//hieronder komt de state class van de bottom nav bar
class _BottomNavBarState extends State<BottomNavBar> {
  int _currentIndex = 1; // Home als start

  late final List<Widget> _pages;

  // ✅ 1 accentkleur (professioneel)
  static const Color kPrimary = Color(0xFF3B82F6); // blue
  static const Color kNavBg = Colors.white;

  @override
  void initState() {
    super.initState();
    _pages = [const ActivityPage(), const HomePage(), const OverviewPage()];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kNavBg,
          border: Border(
            top: BorderSide(color: Colors.black.withOpacity(0.06)),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: kNavBg,
          elevation: 0,
          currentIndex: _currentIndex,
          selectedItemColor: kPrimary,
          unselectedItemColor: const Color(0xFF94A3B8),
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.monitor_heart),
              label: 'Activity',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Overview',
            ),
          ],
        ),
      ),
    );
  }
}
