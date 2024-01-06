import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:merchantfuel/pages/add_product_page.dart';

class ContainerBuilder {
  static Widget buildContainer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const AddProductPage(isEditMode: false, defaultPrice: 0.00,)));
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 25),
          width: double.infinity,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 5,
                offset: const Offset(0, 3), 
              ),
            ],
          ),
          child: const Center(
            child: Text(
              "+",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ImageContainerBuilder {
  static Widget buildContainerWithImage(
      BuildContext context, String foodName, double price, String imagePath, String tags, String description, String imageBase64, int id) {

      List<String> tagList = tags.split(',').map((tag) => tag.trim()).toList();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 25),
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Base64ImageWidget(
                base64Image: imagePath,
              )
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foodName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      overflow: TextOverflow.ellipsis
                    ),
                  ),
                  Text(
                    "RM ${price.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddProductPage(
                        defaultName: foodName,
                        defaultTags: tagList,
                        defaultDescription: description,
                        defaultPrice: price,
                        isEditMode: true,
                        base64Image: imageBase64, 
                        id: id,
                      ),
                    ),
                  );
                },
                child: const Icon(Icons.edit),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class Base64ImageWidget extends StatelessWidget {
  final String base64Image;

  const Base64ImageWidget({super.key, required this.base64Image});

  @override
  Widget build(BuildContext context) {
    // Decode base64 image
    List<int> imageBytes = base64Decode(base64Image);
    MemoryImage memoryImage = MemoryImage(Uint8List.fromList(imageBytes));

    return Image.memory(
      memoryImage.bytes,
      fit: BoxFit.cover, // Adjust the fit as needed
      width: 60, // Adjust the width as needed
      height: 60, // Adjust the height as needed
    );
  }
}
