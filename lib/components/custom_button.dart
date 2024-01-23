import 'package:flutter/material.dart';
import 'package:studyfuel/theme/colors.dart';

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
            gradient: !disabled ? const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0xFF1B59AD), Color(0xFF004AAD)],
              tileMode: TileMode.repeated,
            ) : null,
            color: disabled ? Colors.grey : null,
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
