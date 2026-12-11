import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:store2/home.dart';

import '../components/buttombar.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<String> favoriteIds = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserFavorites();
  }

  Future<void> _loadUserFavorites() async {
    setState(() {
      isLoading = true;
    });

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final favs = userDoc.data()?['favorites'];

    setState(() {
      favoriteIds = List<String>.from(favs ?? []);
      isLoading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton( shape: CircleBorder(),onPressed: (){        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=>MyHomePage()));
      },child: Icon(Icons.home,color: Colors.white70,),),
      bottomNavigationBar: BottomBar(),
      appBar: AppBar(
        title: const Text('Favorite Products'),
      ),
      body:  isLoading
          ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(child: Lottie.asset("assets/lottie/loader.json", height: 100)))
          : favoriteIds.isEmpty
          ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: const Center(child: Text("No favorite products yet")))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .where('isFeatured', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error loading data'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Lottie.asset("assets/lottie/loader.json", height: 500));
          }

          final allProducts = snapshot.data!.docs;
          // Filter by user favorites
          final favoriteProducts = allProducts.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return favoriteIds.contains(data['id']);
          }).toList();

          if (favoriteProducts.isEmpty) {
            return const Center(child: Text("No favorite products found"));
          }

          return Container(
            decoration:  BoxDecoration(
              gradient: LinearGradient(

                colors: [baseColor!, second], // Green Gradient Example
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),

            child: ListView.builder(
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                final product = favoriteProducts[index];
                final data = product.data() as Map<String, dynamic>;

                final String base64Image = data["imageBase64"].split(',').last;
                final Uint8List imageBytes = base64Decode(base64Image);
                final String name = data["name"] ?? "No Name";
                final double price = data["price"] ?? 0;
                final double originalPrice = data["originalPrice"] ?? 0;
                final String productId = data["id"];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: Image.memory(imageBytes, width: 50, height: 50, fit: BoxFit.cover),
                    title: Text(name),
                    subtitle: Row(
                      children: [
                        Text("\$${price.toStringAsFixed(2)}", style: const TextStyle(decoration: TextDecoration.lineThrough)),
                        const SizedBox(width: 8),
                        Text("\$${originalPrice.toStringAsFixed(2)}", style: const TextStyle(color: Colors.green)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        favoriteIds.contains(productId) ? Icons.favorite : Icons.favorite_border,
                        color: favoriteIds.contains(productId) ? Colors.red : Colors.grey,
                      ),
                      onPressed: () async {
                        final uid = FirebaseAuth.instance.currentUser!.uid;
                        final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

                        if (favoriteIds.contains(productId)) {
                          await userRef.update({
                            'favorites': FieldValue.arrayRemove([productId])
                          });
                        } else {
                          await userRef.update({
                            'favorites': FieldValue.arrayUnion([productId])
                          });
                        }

                        _loadUserFavorites(); // Refresh state
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
