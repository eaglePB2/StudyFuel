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
        width: MediaQuery.of(context).orientation == Orientation.portrait
            ? MediaQuery.of(context).size.width * 0.5
            : MediaQuery.of(context).size.width * 0.2,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // image
            Center(
              child: Image.network(
                partner.partnerImage,
                height: MediaQuery.of(context).size.height * 0.17,
              ),
            ),
            const SizedBox(height: 10),
            // text
            Text(
              partner.shopName.length > 15
                  ? '${partner.shopName.substring(0, 15)}...' // Display first 100 characters followed by ellipsis
                  : partner.shopName,
              style: GoogleFonts.notoSansMono(fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              partner.address.length > 15
                  ? '${partner.address.substring(0, 15)}...' // Display first 100 characters followed by ellipsis
                  : partner.address,
              style: GoogleFonts.notoSansMono(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
