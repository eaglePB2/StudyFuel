import 'package:flutter/material.dart';
import 'package:merchantfuel/theme/colors.dart';

class CustomButton extends StatelessWidget {
  //final controller;
  final String label;
  final bool disabled;

  const CustomButton({
    super.key,
    required this.label,
    required this.onTap,
    this.disabled = false,
  });

  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(25),
        margin: const EdgeInsets.symmetric(horizontal: 25),
        decoration: BoxDecoration(
            color: disabled ? Colors.grey : primaryColorAlt,
            borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: disabled ? Colors.white54 : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}
