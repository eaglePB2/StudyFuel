import 'package:flutter/material.dart';
import 'package:merchantfuel/components/custom_footer.dart';
import 'package:merchantfuel/pages/order_page.dart';
import 'package:merchantfuel/pages/product_list_page.dart';
import 'package:merchantfuel/pages/menu_page.dart';
import 'package:merchantfuel/pages/profile_page.dart';

class BasePage extends StatefulWidget {
  const BasePage({super.key});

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
            child: const OrderPage(),
          ),
          Offstage(
            offstage: currentIndex != 2,
            child: const ProductListPage(),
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
