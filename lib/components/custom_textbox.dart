import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studyfuel/theme/colors.dart';

class CustomTextBox extends StatelessWidget {
  final String text;
  final String sectionName;
  final void Function()? onPressed;

  const CustomTextBox({
    super.key,
    required this.text,
    required this.sectionName,
    required this.onPressed,
  });
  
  

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.only(left: 15, bottom: 15,),
      margin: const EdgeInsets.only(left: 20, right: 20, top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        
        const SizedBox(height: 10),

        //section name
        Text(sectionName, style: GoogleFonts.notoSansMono(color: primaryColorAlt, fontSize: 20, fontWeight: FontWeight.bold),),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            //text
            Text(text, style: const TextStyle(color: Colors.black),),

            //edit button
            IconButton(onPressed: onPressed, icon: const Icon(Icons.edit, color: primaryColorAlt,)),
          ],
        ),
      ]),
    );
  }
}
