import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../home.dart';

class Header extends StatefulWidget {
  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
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
    Size size = MediaQuery.of(context).size;

    return SliverList(
      delegate: SliverChildListDelegate([
        Stack(
          children: [
            Container(

              padding: EdgeInsets.symmetric(horizontal: 10),
              height: size.height / 8 , // Extra space for floating field
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(45)),

                color: Theme.of(context).cardTheme.color, // 🌙 or 🌞 auto
              ),
              child: Column(
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return  const Text("");
                              }

                              final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                              final name = data['name'] ?? 'No name';

                              return Text('Welcome : ${name}' ,style: TextStyle(fontSize: 20 ,fontWeight: FontWeight.bold, color: Theme.of(context).appBarTheme.backgroundColor,), );
                            },
                          ),

                        ],
                      ),
                      Spacer(),
                      // Text(
                      //   "154 \$",
                      //   style: TextStyle(
                      //       color: Colors.white70,
                      //       fontWeight: FontWeight.bold,
                      //       fontSize: 18),
                      // ),
                    ],
                  ),
                SizedBox(height: 10,)
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,

              child: Center(
                child: Container(
                  height: 50,
                  width: size.width * 0.8,
                  child: Card(
                    color: Colors.white70,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: "Type something...".tr,
                          border: InputBorder.none,
                          suffixIcon: Icon(Icons.search, color: Colors.black),
                        ),
                        onChanged: (value) {
                          productController.searchProducts(value);
                        },
                      ),

                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ]),
    );
  }
}
