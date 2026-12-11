import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductPage extends StatefulWidget {
  final String productID;
  final String name;
  final String description;
  final double price;
  final bool inStock;
  final int numberofreview;
  final int dateinstock;
  final String warranty;
  final Uint8List image;
  final Map<String, dynamic> specs;

  const ProductPage({
    super.key,
    required this.productID,
    required this.name,
    required this.description,
    required this.price,
    required this.inStock,
    required this.numberofreview,
    required this.dateinstock,
    required this.warranty,
    required this.image,
    required this.specs,
  });

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  bool isAdding = false;

  Future<void> _addToCart(BuildContext context) async {
    setState(() => isAdding = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
    final userDoc = await userRef.get();

    final List<dynamic> cart = userDoc.data()?['cart'] ?? [];

    final exists = cart.any((item) => item['productId'] == widget.productID);

    if (!exists) {
      await userRef.update({
        'cart': FieldValue.arrayUnion([
          {'productId': widget.productID, 'quantity': 1}
        ])
      });

      _showAlert(context, 'Success'.tr, 'Added to cart!'.tr);
    } else {
      _showAlert(context, 'Info'.tr, 'Already in cart.'.tr);
    }

    setState(() => isAdding = false);
  }

  void _showAlert(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: Text('OK'.tr),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecSection() {
    if (widget.specs.isEmpty) {
      return Text("No specs available".tr);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.specs.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Text("${entry.key.tr}: ", style: const TextStyle(fontSize: 20)),
              Expanded(child: Text(entry.value.toString())),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
      ),
      body: Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Image
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: baseColor!.withOpacity(0.5),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                      BoxShadow(
                        color: second.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(widget.image, height: 250),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title & Price
              Text(widget.name,
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${widget.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton(
                    onPressed: null,
                    style: ElevatedButton.styleFrom(
                      disabledForegroundColor: Colors.white,
                      disabledBackgroundColor:
                      widget.inStock ? Colors.green : Colors.red,
                    ),
                    child: Text(widget.inStock ? 'In Stock'.tr : 'Out of Stock'.tr),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              Row(
                children: [
                  Text("Warranty: ".tr, style: const TextStyle(fontSize: 20)),
                  Text(widget.warranty, style: const TextStyle(fontSize: 20)),
                ],
              ),
              Row(
                children: [
                  Text("Reviews: ".tr, style: const TextStyle(fontSize: 20)),
                  Text("${widget.numberofreview}", style: const TextStyle(fontSize: 20)),
                ],
              ),
              Row(
                children: [
                  Text("Restock in:".tr,
                      style: const TextStyle(fontSize: 20)),
                  Text("${widget.dateinstock} days".tr,
                      style: const TextStyle(fontSize: 20)),
                ],
              ),

              const Divider(height: 32),

              // Description
              Text(
                widget.description,
                style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
              ),

              const Divider(height: 32),

              // Specs
              Text('Specifications'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildSpecSection(),

              const SizedBox(height: 30),

              // Add to Cart
              ElevatedButton(
                onPressed: widget.inStock ? () => _addToCart(context) : null,
                child: isAdding
                    ? const CircularProgressIndicator()
                    : Text("Add to Cart".tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
