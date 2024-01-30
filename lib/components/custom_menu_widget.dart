import 'package:flutter/material.dart';
import 'package:studyfuel/theme/colors.dart';

class SettingsListItem extends StatelessWidget {
  final String title;
  final IconData iconData;
  final VoidCallback onTap;
  final Color? textColor;

  const SettingsListItem({super.key, 
    required this.title,
    required this.iconData,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.symmetric(horizontal: 15),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: primaryColor.withOpacity(0.1),
            ),
            child: Icon(iconData, color: primaryColorAlt),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: textColor ?? ((currentBrightness == Brightness.light) ? Colors.black : Colors.white),
            ),
          ),
          trailing: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: Colors.grey.withOpacity(0.1),
            ),
            child: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
