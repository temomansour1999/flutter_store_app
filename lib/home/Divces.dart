
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:store2/home/FavoritesPage.dart';

import '../Drwaer/profile.dart';
import '../components/buttombar.dart';
import 'Cart.dart';
import 'DivesList.dart';
import 'categories.dart';
import 'header.dart';

class Devices extends StatefulWidget {
  const Devices({super.key});

  @override
  State<Devices> createState() => _DevicesState();
}

class _DevicesState extends State<Devices> {
  int cartItemCount = 0;



  String selectedCategory = "Phones";
  void _listenToCartChanges() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final cart = snapshot.data()?['cart'] as List<dynamic>? ?? [];
        setState(() {
          cartItemCount = cart.length-1;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _listenToCartChanges();
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(

      body: Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: CustomScrollView(
          slivers: [
            SliverAppBar(

              pinned: true,
              title: Text(
                "TechGens Store",
              ),
              leading: IconButton(
                icon: Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              actions: [


                Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => CartPage()));
                      },
                      icon: Icon(Icons.shopping_cart),
                    ),
                    if (cartItemCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: BoxConstraints(minWidth: 20, minHeight: 20),
                          child: Center(
                            child: Text(
                              '$cartItemCount',
                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

              ],
            ),
            Header(),
            Categories(
              onCategorySelected: (String cat) {
                setState(() => selectedCategory = cat);
              },
            ),
            DevicesList(
                category: selectedCategory
            ),
            // SliverList(
            //     delegate: SliverChildListDelegate([
            //   Text(
            //     "Hamberger",
            //     style: TextStyle(fontSize: 30),
            //   )
            // ]))
          ],
        ),
      ),
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton( shape: CircleBorder(),onPressed: (){},child: Icon(Icons.home),),
      bottomNavigationBar: BottomBar(),
    );
  }
}
