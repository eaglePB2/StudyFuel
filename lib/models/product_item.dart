import 'package:flutter/material.dart';
import 'package:merchantfuel/models/product.dart';
import 'package:merchantfuel/pages/add_product_page.dart';

class ContainerBuilder {
  static Widget buildContainer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AddProductPage(
                        isEditMode: false,
                        defaultPrice: 0.00,
                      )));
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
      BuildContext context,
      String foodName,
      double price,
      String imagePath,
      String tags,
      String description,
      String imageBase64,
      int quantity,
      int id,
      int productStatus,
      Function() onProductDeleted,
      Function(int value) onProductActivate,
      List<Product> products) {
    List<String> tagList = tags.split(',').map((tag) => tag.trim()).toList();

    return Padding(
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
                defaultQuantity: quantity,
                isEditMode: true,
                base64Image: imageBase64,
                id: id,
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 25),
          width: double.infinity,
          height: 100,
          child: Dismissible(
            key: Key(id.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              child: const Padding(
                padding: EdgeInsets.only(
                    right: 16.0), // Adjust the right padding as needed
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            onDismissed: (direction) async {
              await Future.delayed(const Duration(milliseconds: 500));
              products.removeWhere((product) => product.id == id);
              onProductDeleted();
            },
            child: Container(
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
                    child: Image.network(
                      imagePath,
                      width: 72,
                      height: 72,
                    ),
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
                            overflow: TextOverflow.ellipsis,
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
                  Switch(
                    value: (productStatus == 1),
                    onChanged: (value) async {
                      await Future.delayed(const Duration(milliseconds: 500));
                      onProductActivate(value ? 1 : 2);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
