import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'adminorders.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _CatController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _stockCountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _warrantyController = TextEditingController();
  final TextEditingController _voltageController = TextEditingController();
  final TextEditingController _powerController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();

  bool isFeatured = false;

  String? base64Image;
  File? selectedImage;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final bytes = await picked.readAsBytes();
      base64Image = "data:image/jpeg;base64,${base64Encode(bytes)}";
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  // Future<void> submitProduct() async {
  //   if (!_formKey.currentState!.validate() || base64Image == null) return;
  //
  //   await FirebaseFirestore.instance.collection('products').add({
  //     'name': _nameController.text.trim(),
  //     'details': _descController.text.trim(),
  //     'price': double.parse(_priceController.text),
  //     'imageBase64': base64Image,
  //     'Category' :selectedCategory,
  //     'isFavorite' : false
  //   });
  //
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text("Product added!")),
  //   );
  //
  //   _formKey.currentState!.reset();
  //   setState(() {
  //     selectedImage = null;
  //     base64Image = null;
  //   });
  // }

  Future<void> submitProduct() async {
    final random = Random();
    final randomUid1 = random.nextInt(90000000) + 10000000; // 8-digit number
    final randomUid2 = random.nextInt(90000000) + 10000000; // 8-digit number
    final randomUid = randomUid2+randomUid1;
    final productUid = randomUid.toString();
    if (!_formKey.currentState!.validate() || base64Image == null) return;

    final double price = double.parse(_priceController.text);
    final double discountPercent = double.tryParse(_discountController.text) ?? 0;
    final double originalPrice = price / (1 - discountPercent / 100);
    final int stock = int.tryParse(_stockCountController.text) ?? 0;

    final String productName = _nameController.text.trim();

    final QuerySnapshot existing = await FirebaseFirestore.instance
        .collection('products')
        .where('name', isEqualTo: productName)
        .limit(1)
        .get();

    final productData = {
      'name': productName,
      'details': _descController.text.trim(),
      'price': price,
      'originalPrice': originalPrice,
      'discountPercent': discountPercent,
      'brand': _brandController.text.trim(),
      'stockCount': stock,
      'inStock': stock > 0,
      'warranty': _warrantyController.text.trim(),
      'isFeatured': isFeatured,
      'rating': 0.0,
      'numReviews': 0,
      'createdAt': Timestamp.now(),
      'imageBase64': base64Image,
      'Category': selectedCategory,
      'isFavorite': false,
      'id':productUid,
      'specs': {
        'Voltage': _voltageController.text.trim(),
        'Power': _powerController.text.trim(),
        'Color': _colorController.text.trim(),
      },
    };

    if (existing.docs.isNotEmpty) {
      // Update existing product
      await FirebaseFirestore.instance
          .collection('products')
          .doc(existing.docs.first.id)
          .update(productData);

      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Product updated!".tr)),
      );
    } else {
      // Add new product
      await FirebaseFirestore.instance
          .collection('products')
          .add(productData);

      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("New product added!".tr)),
      );
    }

    _formKey.currentState!.reset();
    setState(() {
      selectedImage = null;
      base64Image = null;
      selectedCategory = null;
      isFeatured = false;
    });
  }

  String? selectedCategory;

  final List<DropdownMenuItem<String>> categoryItems = [
    DropdownMenuItem(value: "Phones", child: Text("Phones")),
    DropdownMenuItem(value: "laptop", child: Text("Laptop")),
    DropdownMenuItem(value: "smartwatch", child: Text("Smartwatch")),
    DropdownMenuItem(value: "pc", child: Text("PC")),
    DropdownMenuItem(value: "mouses", child: Text("Mouses")),
    DropdownMenuItem(value: "screens", child: Text("Screens")),
    DropdownMenuItem(value: "cables", child: Text("Cables")),
  ];
  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      appBar: AppBar(title:  Text("Add Product (Admin)".tr
      ,
      ),
      ),
      body: Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child:ListView(
              children: [
                 Text("Basic Information".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  decoration:  InputDecoration(
                    labelText: "Product Name".tr,
                    hintText: "e.g., Samsung Smart TV 55".tr,
                    helperText: "This is the name shown to customers".tr,
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration:  InputDecoration(
                    labelText: "Category".tr,
                    helperText: "Choose the type of device".tr,
                  ),
                  items: categoryItems,
                  onChanged: (value) => setState(() => selectedCategory = value),
                  validator: (value) => value == null ? 'Please select a category' : null,
                ),
                TextFormField(
                  controller: _brandController,
                  decoration:  InputDecoration(
                    labelText: "Brand".tr,
                    hintText: "e.g., LG, HP, Apple".tr,
                    helperText: "Manufacturer or brand name".tr,
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _descController,
                  decoration:  InputDecoration(
                    labelText: "Description".tr,
                    hintText: "Write a brief description of the product".tr,
                    helperText: "E.g., Features, model, purpose".tr,
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                 Text("Pricing & Stock".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextFormField(
                  controller: _priceController,
                  decoration:  InputDecoration(
                    labelText: "Price (after discount)".tr,
                    prefixText: "\$ ",
                    helperText: "Final price shown to customers".tr,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                  val == null || double.tryParse(val) == null ? 'Enter valid price' : null,
                ),
                TextFormField(
                  controller: _discountController,
                  decoration:  InputDecoration(
                    labelText: "Discount (%)".tr,
                    helperText: "Leave empty if no discount".tr,
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: _stockCountController,
                  decoration:  InputDecoration(
                    labelText: "Stock Quantity".tr,
                    helperText: "How many units available in stock".tr,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                  val == null || int.tryParse(val) == null ? 'Enter valid number' : null,
                ),
                TextFormField(
                  controller: _warrantyController,
                  decoration:  InputDecoration(
                    labelText: "Warranty".tr,
                    hintText: "e.g., 1 year, 6 months".tr,
                    helperText: "Warranty period offered".tr,
                  ),
                ),
                SwitchListTile(
                  value: isFeatured,
                  onChanged: (val) => setState(() => isFeatured = val),
                  title:  Text("Mark as Featured".tr),
                  subtitle:  Text("Show product on homepage or promotional banner".tr),
                ),

                const SizedBox(height: 20),
                 Text("Specifications".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextFormField(
                  controller: _voltageController,
                  decoration:  InputDecoration(
                    labelText: "Voltage".tr,
                    hintText: "e.g., 220V",
                    helperText: "Electrical voltage requirement".tr,
                  ),
                ),
                TextFormField(
                  controller: _powerController,
                  decoration:  InputDecoration(
                    labelText: "Power".tr,
                    hintText: "e.g., 1500W",
                    helperText: "Power consumption in watts".tr,
                  ),
                ),
                TextFormField(
                  controller: _colorController,
                  decoration:  InputDecoration(
                    labelText: "Color".tr,
                    hintText: "e.g., Black, Silver".tr,
                    helperText: "Product's primary color".tr,
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image),
                  label:  Text("Pick Image".tr),
                ),
                if (selectedImage != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.file(selectedImage!, height: 150),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: submitProduct,
                  child:  Text("Submit Product".tr),
                ),
              ],
            )

            ,
          ),
        ),
      ),
    );
  }
}
