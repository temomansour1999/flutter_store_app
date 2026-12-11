import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:store2/Drwaer/AdminAddingElements.dart';
import 'package:store2/Drwaer/adminorders.dart';
import 'package:store2/NotifactionCode/not.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  bool isSubscribed = false;

  void toggleSubscription(bool value) async {
    setState(() {
      isSubscribed = value;
    });

    if (isSubscribed) {
      await FirebaseMessaging.instance.subscribeToTopic("tammam");
      print("Subscribed to topic tammam");
    } else {
      await FirebaseMessaging.instance.unsubscribeFromTopic("tammam");
      print("Unsubscribed from topic tammam");
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;

    return Scaffold(
      appBar: AppBar(
        actions: [
          Row(
            children: [
              Text("Listen to orders".tr),
              Switch(
                value: isSubscribed,
                onChanged: toggleSubscription,
              ),
            ],
          ),
        ],
        title: Text('Admin Dashboard'.tr),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [baseColor!, second],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 30),
              Center(
                child: Lottie.asset(
                  "assets/lottie/Admin.json",
                  height: 250,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => AdminOrderPage()));
                },
                icon: const Icon(Icons.list),
                label: Text('Clints Orders'.tr),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => AdminPage()));
                },
                icon: const Icon(Icons.inventory),
                label: Text('Adding new Products'.tr),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
