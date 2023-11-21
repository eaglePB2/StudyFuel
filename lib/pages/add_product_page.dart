import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:merchantfuel/Services/regex.dart';

class AddProductPage extends StatelessWidget {
  final bool isEditMode;
  final String? defaultName;
  final String? defaultTags;
  final String? defaultDescription;
  final double? defaultPrice;

  const AddProductPage({
    super.key,
    required this.isEditMode,
    this.defaultName,
    this.defaultTags,
    this.defaultDescription,
    this.defaultPrice,
  });

  @override
  Widget build(BuildContext context) {
    String pageTitle = isEditMode ? 'Edit $defaultName' : 'Add New Product';

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
      ),
      body: AddProduct(
        defaultName: defaultName,
        defaultTags: defaultTags,
        defaultDescription: defaultDescription,
        defaultPrice: defaultPrice,
      ),
    );
  }
}

class AddProduct extends StatefulWidget {
  final String? defaultName;
  final String? defaultTags;
  final String? defaultDescription;
  final double? defaultPrice;

  const AddProduct({
    super.key,
    required this.defaultName,
    required this.defaultTags,
    required this.defaultDescription,
    required this.defaultPrice,
  });

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  String? uploadedImagePath;

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        uploadedImagePath = pickedFile.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final validator = RegExInputFormatter.withRegex('^\$|^(0|([1-9][0-9]{0,}))(\\.[0-9]{0,2})?\$');
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: TextEditingController(text: widget.defaultName),
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: TextEditingController(text: widget.defaultTags),
              decoration: const InputDecoration(labelText: 'Tags'),
            ),
            TextField(
              controller: TextEditingController(text: widget.defaultDescription),
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller:
                  TextEditingController(text: (widget.defaultPrice ?? 0.0).toStringAsFixed(2),),
              decoration: const InputDecoration(labelText: 'Price',prefixText: 'RM ',),
              inputFormatters: [validator],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
              
            ),
            // Image upload button using image_picker
            ElevatedButton(
              onPressed: _pickImage,
              child: const Text('Upload Image'),
            ),
      
            // Display the uploaded image (if available)
            if (uploadedImagePath != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: Image.file(
                  File(uploadedImagePath!),
                  width: 128,
                  height: 128,
                  fit: BoxFit.cover,
                ),
              ),
      
            // Submit button (decorative purposes only)
            ElevatedButton(
              onPressed: () {
                // Add logic to handle form submission
                // For now, it's just a decorative button
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Form Submitted!'),
                  ),
                );
              },
              child: const Text('Submit'),
            ),
            // Add more form fields or widgets as needed
          ],
        ),
      ),
    );
  }
}
