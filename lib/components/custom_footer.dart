import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:studyfuel/theme/colors.dart';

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
      color: primaryColorAlt,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 20),
        child: GNav(
          selectedIndex: selectedIndex,
          backgroundColor: primaryColorAlt,
          tabBackgroundColor: Colors.grey.shade300,
          gap: 8,
          onTabChange: onTabChange,
          padding: const EdgeInsets.all(15),
          tabs: const [
            GButton(
              icon: Icons.home,
              text: 'Home',
              textColor: Colors.black,
              iconColor: Colors.white, 
              iconActiveColor: Colors.black, 
            ),
            GButton(
              icon: Icons.local_dining,
              text: 'Orders',
              textColor: Colors.black,
              iconColor: Colors.white, 
              iconActiveColor: Colors.black, 
            ),
            GButton(
              icon: Icons.shopping_cart,
              text: 'Cart',
              textColor: Colors.black,
              iconColor: Colors.white, 
              iconActiveColor: Colors.black, 
            ),
            GButton(
              icon: Icons.settings,
              text: 'Settings',
              textColor: Colors.black,
              iconColor: Colors.white, 
              iconActiveColor: Colors.black, 
            ),
          ],
        ),
      ),
    );
  }
}
