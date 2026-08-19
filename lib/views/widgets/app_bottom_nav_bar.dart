import 'package:flutter/material.dart';

class AppBottomNavBar extends StatelessWidget {
  final int selectedIndex;

  const AppBottomNavBar({super.key, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      // Removed shape and notchMargin to make the top edge flat
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavBarItem(
              context: context,
              icon: Icons.home_outlined,
              label: 'Home',
              index: 0,
              route: '/home',
            ),
            _buildNavBarItem(
              context: context,
              icon: Icons.explore_outlined,
              label: 'Discover',
              index: 1,
              route: '/discover',
            ),
            _buildCenterButton(context), // The new integrated center button
            _buildNavBarItem(
              context: context,
              icon: Icons.people_outline,
              label: 'Social',
              index: 2,
              route: '/social',
            ),
            _buildNavBarItem(
              context: context,
              icon: Icons.person_outline,
              label: 'Profile',
              index: 3,
              route: '/profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/post'),
      customBorder: const CircleBorder(),
      child: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: Color(0xFFFF6B35),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildNavBarItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int index,
    required String route,
  }) {
    final bool isSelected = selectedIndex == index;
    final color = isSelected
        ? const Color(0xFFFF6B35)
        : const Color(0xFF99A1AE);

    return InkWell(
      onTap: () {
        if (!isSelected) {
          // Use pushReplacementNamed to avoid building up a stack of pages
          Navigator.pushReplacementNamed(context, route);
        }
      },
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
