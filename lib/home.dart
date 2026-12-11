import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:store2/Drwaer/AdminAddingElements.dart';
import 'package:store2/Drwaer/profile.dart';

import 'Controller/textsearch.dart';
import 'Drwaer/Auther.dart';
import 'Drwaer/Information.dart';
import 'Drwaer/Setting.dart';

import 'Drwaer/admindashbord.dart';
import 'home/Divces.dart';
import 'home/paypal.dart';
final ProductController productController = Get.put(ProductController());
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final adminEmails = ['temo.mansour.1999@gmail.com', 'admin2@example.com'];

  bool isAdmin(String email) {
    return adminEmails.contains(email);
  }
  User? user = FirebaseAuth.instance.currentUser;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  @override
  void initState() {
    if (user != null) {
      nameController.text = user!.displayName ?? '';
      emailController.text = user!.email ?? '';
      _createUserIfNotExists(user!);
    }
    // TODO: implement initState
    super.initState();
  }
  Future<void> _createUserIfNotExists(User user) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);

    final snapshot = await userDoc.get();

    if (!snapshot.exists) {
      await userDoc.set({
        'uid': user.uid,
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    final ProductController productController = Get.put(ProductController());
    return Scaffold(
      drawer: Drawer(
        child: Container(

          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Column(
            children: [
              // ✅ Drawer Header with Firestore data
              if (user != null)
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const UserAccountsDrawerHeader(


                        accountName: Text("Loading..."),
                        accountEmail: Text(""),
                        currentAccountPicture: CircleAvatar(child: Icon(Icons.person)),
                      );
                    }

                    final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                    final name = data['name'] ?? 'No name';
                    final email = data['email'] ?? '';
                    final base64Image = data['profileImage'];
                    final imageBytes = base64Image != null ? base64Decode(base64Image) : null;

                    return Stack(
                      children: [
                        UserAccountsDrawerHeader(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            // OR use your own color:
                            // color: Colors.black38,
                          ),
                          accountName: Text(name),
                          accountEmail: Text(email),
                          currentAccountPicture: CircleAvatar(
                            backgroundImage: imageBytes != null
                                ? MemoryImage(imageBytes)
                                : null,
                            child: imageBytes == null ? Icon(Icons.person, size: 40) : null,
                          ),
                        ),
                        Positioned(
                          top: 40,
                          right: 8,
                          child: IconButton(
                            icon: const Icon(Icons.edit, ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) =>  ProfilePage()),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),

              // ✅ Admin item
              user != null && isAdmin(user!.email!)
                  ? ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title:  Text("Admin".tr),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminDashboardPage(),
                  ),
                ),
              )
                  : const SizedBox(),

              // ✅ Main Items
              ListTile(
                leading: const Icon(Icons.home),
                title:  Text("Home".tr),
                onTap: () => Navigator.pop(context),
              ),



              ListTile(
                leading: const Icon(Icons.account_box_rounded),
                title:  Text("Auther".tr),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        Auther(url: "https://tammam-graphic-desginer.webflow.io"),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title:  Text("Setting".tr),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Setting()),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title:  Text("About".tr),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const About()),
                ),
              ),

              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title:  Text("logout".tr, style: TextStyle(color: Colors.red)),
                onTap: () async {
                  GoogleSignIn googlesigin = GoogleSignIn();
                  googlesigin.disconnect();
                  await FirebaseAuth.instance.signOut();
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil("login", (route) => false);
                },
              ),

              const Spacer(),

              Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(100),
                    topRight: Radius.circular(0),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Container(
                  height: 50,
                  width: 500,
                  child: Center(
                    child: Text(
                      "@temo",
                      style: TextStyle(
                          fontSize: 25, color: Colors.white.withOpacity(0.5)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      body: Devices(),
    );
  }
}
