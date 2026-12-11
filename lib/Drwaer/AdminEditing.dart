import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditProductPage extends StatefulWidget {
  final String productId;
  final Map<String, dynamic> productData;

  const EditProductPage({
    Key? key,
    required this.productId,
    required this.productData,
  }) : super(key: key);

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _originalPriceController;
  late TextEditingController _brandController;
  late TextEditingController _detailsController;
  late TextEditingController _discountPercentController;
  late TextEditingController _stockCountController;
  late TextEditingController _warrantyController;
  late TextEditingController _categoryController;
  late TextEditingController _colorController;
  late TextEditingController _powerController;
  late TextEditingController _voltageController;

  String? imageBase64;

  @override
  void initState() {
    super.initState();

    final data = widget.productData;

    _nameController = TextEditingController(text: data['name']);
    _priceController = TextEditingController(text: data['price'].toString());
    _originalPriceController = TextEditingController(text: data['originalPrice'].toString());
    _brandController = TextEditingController(text: data['brand']);
    _detailsController = TextEditingController(text: data['details']);
    _discountPercentController = TextEditingController(text: data['discountPercent'].toString());
    _stockCountController = TextEditingController(text: data['stockCount'].toString());
    _warrantyController = TextEditingController(text: data['warranty']);
    _categoryController = TextEditingController(text: data['Category']);
    _colorController = TextEditingController(text: data['specs']?['Color'] ?? '');
    _powerController = TextEditingController(text: data['specs']?['Power'] ?? '');
    _voltageController = TextEditingController(text: data['specs']?['Voltage'] ?? '');

    imageBase64 = data['imageBase64'];
  }

  Future<void> _saveChanges() async {
    try {
      await FirebaseFirestore.instance.collection('products').doc(widget.productId).update({
        'name': _nameController.text,
        'price': double.tryParse(_priceController.text) ?? 0,
        'originalPrice': double.tryParse(_originalPriceController.text) ?? 0,
        'brand': _brandController.text,
        'details': _detailsController.text,
        'discountPercent': double.tryParse(_discountPercentController.text) ?? 0,
        'stockCount': int.tryParse(_stockCountController.text) ?? 0,
        'warranty': _warrantyController.text,
        'Category': _categoryController.text,
        'specs': {
          'Color': _colorController.text,
          'Power': _powerController.text,
          'Voltage': _voltageController.text,
        },
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: controller,
        keyboardType: type ?? TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (imageBase64 == null || imageBase64!.isEmpty) {
      return const Text('No image available');
    }

    try {
      Uint8List imageBytes = base64Decode(imageBase64!);
      return Image.memory(imageBytes, height: 200);
    } catch (e) {
      return const Text('Invalid image data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildImagePreview(),
            const SizedBox(height: 12),
            _buildTextField('Name', _nameController),
            _buildTextField('Price', _priceController, type: TextInputType.number),
            _buildTextField('Original Price', _originalPriceController, type: TextInputType.number),
            _buildTextField('Brand', _brandController),
            _buildTextField('Details', _detailsController),
            _buildTextField('Discount %', _discountPercentController, type: TextInputType.number),
            _buildTextField('Stock Count', _stockCountController, type: TextInputType.number),
            _buildTextField('Warranty', _warrantyController),
            _buildTextField('Category', _categoryController),
            const Divider(height: 24),
            _buildTextField('Color', _colorController),
            _buildTextField('Power', _powerController),
            _buildTextField('Voltage', _voltageController),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _saveChanges,
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
