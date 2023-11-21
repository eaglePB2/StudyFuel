import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:merchantfuel/theme/colors.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChange;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: primaryColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 20),
        child: GNav(
          selectedIndex: selectedIndex,
          backgroundColor: primaryColor,
          tabBackgroundColor: Colors.grey.shade300,
          gap: 8,
          onTabChange: onTabChange,
          padding: const EdgeInsets.all(15),
          tabs: const [
            GButton(
              icon: Icons.mobile_friendly,
              text: 'Dashboard',
            ),
            GButton(
              icon: Icons.shopping_basket,
              text: 'Orders',
            ),
            GButton(
              icon: Icons.add_box,
              text: 'Products',
            ),
            GButton(
              icon: Icons.settings,
              text: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
