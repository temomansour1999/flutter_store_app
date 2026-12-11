import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:store2/Drwaer/profile.dart';
import 'package:store2/home.dart';

import '../components/buttombar.dart';
import 'oreder.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> cartItems = [];
  double total = 0.0;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchCartData();
  }

  Future<void> fetchCartData() async {
    setState(() {
      isLoading = true;
    });

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final List<dynamic> cart = userDoc.data()?['cart'] ?? [];

    List<Map<String, dynamic>> items = [];
    double sum = 0.0;

    for (var item in cart) {
      final productSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('id', isEqualTo: item['productId'])
          .limit(1)
          .get();

      if (productSnapshot.docs.isNotEmpty) {
        final productData = productSnapshot.docs.first.data();
        final quantity = item['quantity'] ?? 1;
        final price = productData['price'] ?? 0;
        sum += price * quantity;

        items.add({
          'data': productData,
          'quantity': quantity,
        });
      }
    }

    setState(() {
      cartItems = items;
      total = sum;
      isLoading = false;
    });
  }

  Future<void> _updateQuantity(String productId, int newQuantity) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    final snapshot = await userRef.get();
    final List<dynamic> currentCart = snapshot.data()?['cart'] ?? [];

    // Remove old entry
    final updatedCart =
        currentCart.where((item) => item['productId'] != productId).toList();

    // Add updated quantity
    updatedCart.add({'productId': productId, 'quantity': newQuantity});

    await userRef.update({'cart': updatedCart});
    await fetchCartData();
  }

  Future<void> _removeFromCart(String productId, int quantity) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    await userRef.update({
      'cart': FieldValue.arrayRemove([
        {'productId': productId, 'quantity': quantity}
      ])
    });

    await fetchCartData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Item removed from cart')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        onPressed: () {
          Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => MyHomePage()));
        },
        child: Icon(
          Icons.home,
          color: Colors.white70,
        ),
      ),
      bottomNavigationBar: BottomBar(),
      appBar: AppBar(title: Text('Cart'.tr)),
      body: isLoading
          ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(child: Column(
            children: [

              Lottie.asset("assets/lottie/payment.json", height: 200),
              Text("Loading...".tr ,style: TextStyle(fontSize: 30),),

            ],
          )))

        : cartItems.isEmpty
              ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(child: Text('Your cart is empty.'.tr)))
              : Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Text(
                              'Total '.tr,
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ' \$${total.toStringAsFixed(2)}',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                            Spacer(),
                            MaterialButton(
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(builder: (context)=>OrderPage()));
                              },
                              child:  Text("Confirm ".tr),
                              color: Theme.of(context).cardTheme.color,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: cartItems.length,
                          itemBuilder: (context, index) {
                            final item = cartItems[index];
                            final data = item['data'];
                            final quantity = item['quantity'];
                            final price = data['price'] ?? 0;

                            return ListTile(
                              leading: Image.memory(base64Decode(
                                  data['imageBase64'].split(',').last)),
                              title: Text(data['name']),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(style: TextStyle(fontWeight: FontWeight.bold),
                                          'Qty:'.tr),
                                      Text(style: TextStyle(fontWeight: FontWeight.bold),
                                          '$quantity  | '),
                                      Text(style: TextStyle(color: Colors.green),
                                          '\$${(price * quantity).toStringAsFixed(2)}'),

                                    ],
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.remove),
                                        onPressed: () async {
                                          if (quantity > 1) {
                                            await _updateQuantity(
                                                data['id'], quantity - 1);
                                          } else {
                                            // Optional: Ask if they want to remove it
                                            await _removeFromCart(
                                                data['id'], quantity);
                                          }
                                        },
                                      ),
                                      Text('$quantity'),
                                      IconButton(
                                        icon: Icon(Icons.add),
                                        onPressed: () async {
                                          await _updateQuantity(
                                              data['id'], quantity + 1);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              onLongPress: () =>
                                  _removeFromCart(data['id'], quantity),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
              ),
    );
  }
}
