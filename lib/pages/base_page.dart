import 'package:flutter/material.dart';
import 'package:studyfuel/components/custom_footer.dart';
import 'package:studyfuel/pages/activity_page.dart';
import 'package:studyfuel/pages/cart_page.dart';
import 'package:studyfuel/pages/menu_page.dart';
import 'package:studyfuel/pages/profile_page.dart';

class BasePage extends StatefulWidget {
  final int currentIndex;
  const BasePage({super.key, required this.currentIndex});

  @override
  _BasePageState createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  int currentIndex = 0;

  void onTabChange(int index) {
    setState(() {
      currentIndex = index;
    });
    
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Offstage(
            offstage: currentIndex != 0,
            child: const MenuPage(),
          ),
          Offstage( 
            offstage: currentIndex != 1,
            child: const ActivityPage(),
          ),
          Offstage(
            offstage: currentIndex != 2,
            child: const CartPage(),
          ),
          Offstage(
            offstage: currentIndex != 3,
            child: const ProfilePage(),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: currentIndex,
        onTabChange: onTabChange,
      ),
    );
  }
}
