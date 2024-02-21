import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/models/food.dart';
import 'dart:math';

class FoodTile extends StatelessWidget {
  final Food food;
  final void Function()? onTap;
  const FoodTile({
    super.key,
    required this.food,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: currentBrightness == Brightness.light
              ? Colors.grey[100]
              : Colors.grey[500],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // image
                Image.network(
                  food.imagePath,
                  height: 60,
                  errorBuilder: (BuildContext context, Object exception,
                      StackTrace? stackTrace) {
                    return Image.asset(
                      "assets/products/cooking.png",
                      height: 60,
                    );
                  },
                ),
                const SizedBox(width: 20),
                // name, price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // name
                    Text(
                      food.name
                              .split(RegExp(r'\s+'))
                              .where((word) => word.isNotEmpty)
                              .fold<List<String>>([''], (lines, word) {
                                String currentLine = lines.last;

                                if (('$currentLine $word').length <= 15) {
                                  lines[lines.length - 1] =
                                      (currentLine.isEmpty)
                                          ? word
                                          : '$currentLine $word';
                                } else {
                                  lines.add(word);
                                }

                                return lines;
                              })
                              .join('\n')
                              .substring(0, min(30, food.name.length)) +
                          (food.name.length > 30 ? '...' : ''),
                      style: GoogleFonts.notoSansMono(fontSize: 14),
                    ),

                    const SizedBox(height: 10),
                    // price
                    Text('RM ${food.price.toStringAsFixed(2)}'),
                  ],
                ),
              ],
            ),
            // rating
            Column(
              children: [
                Text((food.rating).toStringAsFixed(1)),
                Icon(
                  Icons.star,
                  color: Colors.yellow[800],
                  size: 28,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
