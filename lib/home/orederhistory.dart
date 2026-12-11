import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() => isLoading = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('orders2')
        .where('userId', isEqualTo: uid)
        .orderBy('orderedAt', descending: true)
        .get();

    setState(() {
      orders = snapshot.docs.map((doc) => doc.data()).toList();
      isLoading = false;
    });
  }

  String formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    return "${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} "
        "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      appBar: AppBar(title: Text('My Orders'.tr)),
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
          : orders.isEmpty
          ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(child: Text("No orders yet.".tr)))
          : Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
            final order = orders[index];
            final products = List<Map<String, dynamic>>.from(order['products'] ?? []);
            final date = order['orderedAt'] as Timestamp;

            return ExpansionTile(
              title: Row(
                children: [
                  Text(
                    "Order:".tr,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "\$${order['totalAmount'].toStringAsFixed(2)}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              subtitle: Row(
                children: [
                  Text("Status:".tr),
                  Text("${order['status']}".tr),
                  Text("${formatTimestamp(date)}"),

                ],
              ),
              children: products.map((product) {
                return ListTile(
                  leading: Image.memory(
                    base64Decode(product['imageBase64'].split(',').last),
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(product['name']),
                  subtitle: Row(
                    children: [
                      Text(
                        "Qty:".tr,
                        style: TextStyle(color: Colors.green),
                      ),
                      Text(
                        "${product['quantity']} • \$${(product['price'] * product['quantity']).toStringAsFixed(2)}",
                        style: TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
                    },
                  ),
          ),
    );
  }
}
