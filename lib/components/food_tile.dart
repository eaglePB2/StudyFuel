import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/models/food.dart';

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //image
            Center(
                child: Image.asset(food.imagePath,
                    height: MediaQuery.of(context).size.height * 0.17)),
            //text
            Text(
              food.name,
              style: GoogleFonts.notoSansMono(fontSize: 20),
            ),
            //price
            SizedBox(
              width: 160,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //price
                    Text(
                      'RM${food.price}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.yellow[700]),
                        Text(food.rating),
                      ],
                    )
                    //rating
                  ]),
            )
          ],
        ),
      ),
    );
  }
}
