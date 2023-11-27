import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/models/partners.dart';

class PartnerTile extends StatelessWidget {
  final Partner partner;
  final void Function()? onTap;
  const PartnerTile({
    super.key,
    required this.partner,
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
              child: Image.asset(partner.headerImage,
                  height: MediaQuery.of(context).size.height * 0.17),
            ),
            //text
            Text(
              partner.name,
              style: GoogleFonts.notoSansMono(fontSize: 20),
            ),
            //price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    //rating
                    Icon(Icons.star, color: Colors.yellow[700]),
                    Text(partner.rating.toString()),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
