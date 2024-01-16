import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'dart:async';

import 'package:merchantfuel/Services/regex.dart';
import 'package:merchantfuel/api/create_product.dart';
import 'package:merchantfuel/api/edit_product.dart';
import 'package:merchantfuel/theme/colors.dart';

class AddProductPage extends StatelessWidget {
  final bool isEditMode;
  final int? id;
  final String? defaultName;
  final List<String>? defaultTags;
  final String? defaultDescription;
  final int? defaultQuantity;
  final double? defaultPrice;
  final String? base64Image;

  const AddProductPage({
    super.key,
    required this.isEditMode,
    this.id,
    this.defaultName,
    this.defaultTags,
    this.defaultDescription,
    this.defaultQuantity,
    this.defaultPrice,
    this.base64Image,
  });

  @override
  Widget build(BuildContext context) {
    String pageTitle = isEditMode ? 'Edit $defaultName' : 'Add New Product';

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
        backgroundColor: primaryColorAlt,
      ),
      body: AddProduct(
        id: id,
        defaultName: defaultName,
        defaultTags: defaultTags,
        defaultDescription: defaultDescription,
        defaultQuantity: defaultQuantity,
        defaultPrice: defaultPrice,
        base64Image: base64Image,
        isEditMode: isEditMode,
      ),
    );
  }
}

class AddProduct extends StatefulWidget {
  final int? id;
  final String? defaultName;
  final List<String>? defaultTags;
  final String? defaultDescription;
  final int? defaultQuantity;
  final double? defaultPrice;
  final String? base64Image;
  final bool isEditMode;

  const AddProduct({
    super.key,
    required this.id,
    required this.defaultName,
    required this.defaultTags,
    required this.defaultDescription,
    required this.defaultQuantity,
    required this.defaultPrice,
    required this.base64Image,
    required this.isEditMode,
  });

  @override
  State<AddProduct> createState() => _AddProductState(isEditMode: isEditMode);
}

class _AddProductState extends State<AddProduct> {
  late XFile uploadedImagePath = XFile('');
  late TextEditingController nameController;
  late TextEditingController tagsController;
  late TextEditingController descriptionController;
  late TextEditingController quantityController;
  late TextEditingController priceController = TextEditingController(
      text: (widget.defaultPrice ?? 0.0).toStringAsFixed(2));

  List<String> tags = [];
  String base64Image = "";

  String? nameErrorMessage = "";
  String? tagsErrorMessage = "";
  String? descriptionErrorMessage = "";
  String? priceErrorMessage = "";
  String? quantityErrorMessage = "";
  String? imageErrorMessage = "";

  bool nameVerify = false;
  bool tagsVerify = false;
  bool descriptionVerify = false;
  bool priceVerify = false;
  bool quantityVerify = false;
  bool imageVerify = false;
  bool isEditModeLocal = false;

  _AddProductState({required bool isEditMode}) {
    isEditModeLocal = isEditMode;
  }

  final stringValidator = RegExp(r'^(?!\s).+(?<!\s)$');

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.defaultName);
    tagsController = TextEditingController();
    descriptionController =
        TextEditingController(text: widget.defaultDescription);
    quantityController = TextEditingController(
      text: widget.defaultQuantity != null
          ? widget.defaultQuantity.toString()
          : '0',
    );

    priceController = TextEditingController(
        text: (widget.defaultPrice ?? 0.0).toStringAsFixed(2));

    if (widget.defaultTags != null) {
      tags = List.from(widget.defaultTags!);
    }

    validateName(nameController.text);
    _addTag();
    validateTags();
    validateDescription(descriptionController.text);
    validatePrice(priceController.text);
    validateQuantity(quantityController.text);

    base64Image = "";

    // Load and display image in edit mode
    debugPrint(widget.base64Image);
    if (widget.isEditMode && widget.base64Image != null) {
      setState(() {
        base64Image = widget.base64Image!;
      });
    }

    validateImage();
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatioPresets: [
          CropAspectRatioPreset.square,
        ],
        aspectRatio: const CropAspectRatio(
            ratioX: 1, ratioY: 1), // Fixed square aspect ratio
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'Crop the image to 1:1.',
              toolbarColor: primaryColor,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true),
          IOSUiSettings(
            title: 'Crop the image to 1:1.',
          ),
        ],
        compressFormat:
            ImageCompressFormat.jpg, // You can change this based on your needs
      );

      if (croppedFile != null) {
        final bytes = await croppedFile.readAsBytes();
        base64Image = base64Encode(bytes);
        imageVerify = true;
        imageErrorMessage = null;
        setState(() {
          uploadedImagePath = XFile(croppedFile.path);
        });
      } else {
        imageVerify = false;
        imageErrorMessage = 'Image cropping canceled';
      }
    } else {
      imageVerify = false;
      imageErrorMessage = 'Please upload an image.';
    }
  }

  void _addTag() {
    setState(() {
      String inputTags = tagsController.text.trim();

      // Split the input string by commas
      List<String> newTags = inputTags.split(',');
      newTags.removeWhere((tag) => tag.isEmpty);

      // Process each tag separately
      for (String newTag in newTags) {
        newTag = newTag
            .trim(); // Trim each tag to remove leading and trailing spaces

        if (tags.contains(newTag)) {
          tagsErrorMessage = "Tag '$newTag' already exists!";
        } else if (RegExp(r'[!@#$%^&*().?":{}|<>]').hasMatch(newTag)) {
          tagsErrorMessage = "Tag '$newTag' cannot have symbols.";
        } else if (newTag.isNotEmpty) {
          tags.add(newTag);
          tagsErrorMessage = null;
          validateTags();
        }
      }

      tagsController.clear();
    });
  }

  void _removeTag(String tag) {
    setState(() {
      tags.remove(tag);
      validateTags();
    });
  }

  void validateName(String name) {
    setState(() {
      final stringValidator = RegExp(r'^(?!\s).+(?<!\s)$');
      if (nameController.text.isEmpty ||
          !stringValidator.hasMatch(nameController.text) ||
          RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(nameController.text)) {
        nameErrorMessage = "Name cannot be empty.";
        nameVerify = false;
      } else {
        nameErrorMessage = null;
        nameVerify = true;
      }
    });
  }

  void validateTags() {
    setState(() {
      tagsVerify = false;
      if (tags.isEmpty) {
        tagsErrorMessage = "Please add at least one tag.";
      } else {
        // Check individual tags for symbols or repetitions
        Set<String> uniqueTags = Set<String>.from(tags);
        if (uniqueTags.length != tags.length) {
          tagsErrorMessage = "Tags cannot be repeated.";
        } else {
          bool hasSymbols = tags
              .any((tag) => RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(tag));
          if (hasSymbols) {
            tagsErrorMessage = "Tags cannot have symbols.";
          } else {
            tagsErrorMessage = null;
            tagsVerify = true;
          }
        }
      }
    });
  }

  void validateDescription(String description) {
    setState(() {
      // Validate description
      final stringValidator =
          RegExp(r'^(?![\s\S]*?[@#$%^&*()?:{}|<>])(?!\s+$)\S');
      if (descriptionController.text.trim().isEmpty ||
          !stringValidator.hasMatch(descriptionController.text)) {
        descriptionErrorMessage = "Please enter a valid description.";
        descriptionVerify = false;
      } else {
        // Clear error message if description is provided
        descriptionErrorMessage = null;
        descriptionVerify = true;
      }
    });
  }

  void validatePrice(String price) {
    setState(() {
      // Validate price
      if (priceController.text.isEmpty) {
        priceErrorMessage = "Price cannot be empty.";
        priceVerify = false;
      } else if (double.parse(priceController.text) == 0.00) {
        priceErrorMessage = "Price cannot be 0.";
        priceVerify = false;
      } else {
        // Clear error message if price is provided
        priceErrorMessage = null;
        priceVerify = true;
      }
    });
  }

  void validateQuantity(String qty) {
    setState(() {
      // Validate price
      if (quantityController.text.isEmpty) {
        quantityErrorMessage = "quantity cannot be empty.";
        quantityVerify = false;
      } else if (int.parse(quantityController.text) == 0) {
        quantityErrorMessage = "quantity cannot be 0.";
        quantityVerify = false;
      } else {
        // Clear error message if price is provided
        quantityErrorMessage = null;
        quantityVerify = true;
      }
    });
  }

  void formatPrice() {
    if (priceController.text.isNotEmpty) {
      String formattedPrice =
          double.parse(priceController.text).toStringAsFixed(2);
      priceController.text = formattedPrice;
    }
  }

  void formatQty() {
    if (quantityController.text.isNotEmpty) {
      String formattedPrice =
          quantityController.text.replaceAll(RegExp(r'^0+'), '');
      quantityController.text = formattedPrice.isEmpty ? '0' : formattedPrice;
    }
  }

  void validateImage() {
    setState(() {
      if (uploadedImagePath.path.isNotEmpty || base64Image.isNotEmpty) {
        imageErrorMessage = null;
        imageVerify = true;
      } else {
        imageErrorMessage = "Please upload an image.";
        imageVerify = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final validator = RegExInputFormatter.withRegex(
        '^\$|^(0|([1-9][0-9]{0,}))(\\.[0-9]{0,2})?\$');
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: validateName,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  nameErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  nameErrorMessage != null ? 'Please enter a valid name.' : '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            // Tags input section
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: tagsController,
                    decoration: const InputDecoration(
                        labelText: 'Tags',
                        hintText:
                            'The tags is separated with comma (,).'),
                    onSubmitted: (tag) {
                      if (tag.trim().isNotEmpty) {
                        _addTag();
                      }
                    },
                  ),
                ),
                IconButton(
                  onPressed: _addTag,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  tagsErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  tagsErrorMessage ?? '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            // Display added tags
            Wrap(
              spacing: 8.0,
              children: tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag),
                      onDeleted: () => _removeTag(tag),
                    ),
                  )
                  .toList(),
            ),

            //description
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: null, // Set maxLines to null for a multi-line input
              onChanged: validateDescription,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  descriptionErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  descriptionErrorMessage != null
                      ? 'Please enter a valid description.'
                      : '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: false,
                signed: false,
              ),
              onChanged: validateQuantity,
              onEditingComplete: formatQty,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  quantityErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  quantityErrorMessage != null
                      ? 'Please enter a valid quantity.'
                      : '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixText: 'RM ',
              ),
              inputFormatters: [validator],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
              onChanged: validatePrice,
              onEditingComplete: formatPrice,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  priceErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  priceErrorMessage != null
                      ? 'Please enter a valid price.'
                      : '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            // Image upload button using image_picker
            ElevatedButton(
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColorAlt, // Set the background color
              ),
              child: const Text('Upload Image'),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  imageErrorMessage != null ? Icons.close : null,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  imageErrorMessage != null ? 'Please upload an image.' : '',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            // Display the uploaded image (if available)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: uploadedImagePath.path.isNotEmpty
                  ? Column(
                      children: [
                        const Text(
                            "This is how your uploaded image will look like:"),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                              border: Border.all(
                            width: 5,
                          )),
                          child: Image.file(File(uploadedImagePath.path),
                              width: 128, height: 128, fit: BoxFit.cover),
                        ),
                      ],
                    )
                  : base64Image.isNotEmpty
                      ? Column(
                          children: [
                            const Text(
                                "This is how your uploaded image will look like:"),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  width: 5,
                                ),
                              ),
                              child: Image.network(
                                base64Image, // Decode base64 to Uint8List
                                width: 128,
                                height: 128,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        )
                      : Container(), // Empty container if path is empty
            ),

            // Submit button
            ElevatedButton(
              onPressed: (nameVerify &&
                      tagsVerify &&
                      descriptionVerify &&
                      quantityVerify &&
                      priceVerify &&
                      imageVerify)
                  ? () async {
                      // Add logic to handle form submission
                      // Create JSON body
                      Map<String, dynamic> requestBody = {
                        "name": nameController.text,
                        "tags": tags.join(
                            ', '), // Convert list to a comma-separated string
                        "price": priceController.text,
                        "description": descriptionController.text,
                        "quantity": quantityController.text,
                        "capsule_image":
                            base64Image, // Assuming you want the image path
                      };

                      // Convert the map to a JSON string
                      String jsonBody = json.encode(requestBody);
                      debugPrint(jsonBody);

                      if (isEditModeLocal) {
                        // Handle edit logic
                        var res = await EditProductApi.postData(
                            'products/${widget.id}/update', requestBody);
                        var body = json.decode(res);
                        debugPrint(res);
                        if (body['success']) {
                          if (!context.mounted) return;
                          // Display success Snackbar
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Food Edited Successfully!'),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          if (!context.mounted) return;
                          // Display failed Snackbar with error code
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Food Edited Failed! Error: $res'),
                            ),
                          );
                        }
                      } else {
                        // Handle create logic
                        var res = await CreateProductApi.postData(
                            'products/create', requestBody);
                        var body = json.decode(res);
                        debugPrint(res);
                        if (body['success']) {
                          if (!context.mounted) return;
                          // Display success Snackbar
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Food created Successfully!'),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          if (!context.mounted) return;
                          // Display failed Snackbar with error code
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Food creation Failed! Error: $res'),
                            ),
                          );
                        }
                      }
                    }
                  : null, // null onPressed will disable the button
              child: const Text('Submit'),
            ),
            // Add more form fields or widgets as needed
          ],
        ),
      ),
    );
  }
}
