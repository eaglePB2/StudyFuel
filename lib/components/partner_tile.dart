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
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width *
            (MediaQuery.of(context).orientation == Orientation.portrait ? 0.5 : 0.2),
        decoration: BoxDecoration(
          color:  (currentBrightness == Brightness.light) ? Colors.grey[100] : Colors.grey[500],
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
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/partners/alfa.png',
                  height: MediaQuery.of(context).size.height * 0.17,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // text
            _buildText(
              text: partner.shopName,
              fontSize: 15,
            ),
            _buildText(
              text: partner.address,
              fontSize: 12,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildText({required String text, required double fontSize}) {
    
    return Text(
      text.length > 15 ? '${text.substring(0, 15)}...' : text,
      style: GoogleFonts.notoSansMono(
        fontSize: fontSize,
        color: Colors.black,
        ),
      overflow: TextOverflow.ellipsis,
    );
  }
}
