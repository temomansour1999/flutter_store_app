import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Drwaer/AdminEditing.dart';
import '../Drwaer/product.dart';
import 'Products.dart';

class DevicesList extends StatefulWidget {

  final String category;

  const DevicesList({super.key, required this.category});


  @override
  State<DevicesList> createState() => _DevicesListState(

  );
}
TextEditingController _searchController = TextEditingController();
String searchText = "";
class _DevicesListState extends State<DevicesList> {
  Map<String, bool> _favoriteLoading = {};
  bool isloading = true;

  List<QueryDocumentSnapshot> proudcutsdata = [];

  void getdata() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection("products").where("isFeatured" , isEqualTo: true).where("Category" ,isEqualTo : widget.category)
        .get();
    proudcutsdata.addAll(snapshot.docs);
    isloading = false;
    setState(() {
      _searchController.addListener(() {
        setState(() {
          searchText = _searchController.text.trim().toLowerCase();
        });
      });
    });
  }
  void initState() {
    getdata();
    _loadUserFavorites();
    _checkIfAdmin();

    // TODO: implement initState
    super.initState();
  }
  List<String> favoriteIds = [];

  Future<void> _loadUserFavorites() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final favs = userDoc.data()?['favorites'];

    if (mounted) {
      setState(() {
        favoriteIds = List<String>.from(favs ?? []);
      });
    }
  }
  bool isAdmin = false;
  Future<void> _checkIfAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final adminFlag = userDoc.data()?['isAdmin'] ?? false;

    if (mounted) {
      setState(() {
        isAdmin = adminFlag;
      });
    }
  }

// String cat= "Phones";
  Widget build(BuildContext context) {


    final List phoneProducts =proudcutsdata.toList();
    // proudcutsdata.where((p) => p["Category"] == widget.category).toList();
    return SliverToBoxAdapter(
      child: Container(
        height: 240,
        margin: EdgeInsets.only(top: 10),
        child: StreamBuilder<QuerySnapshot>(
          stream: searchText.isEmpty
              ? FirebaseFirestore.instance
              .collection('products')
              .where("isFeatured", isEqualTo: true)
              .where("Category", isEqualTo: widget.category)
              .snapshots()
              : FirebaseFirestore.instance
              .collection('products')
              .where("isFeatured", isEqualTo: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            var phoneProducts = snapshot.data!.docs;
            final filteredProducts = phoneProducts.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final name = data['name']?.toString().toLowerCase() ?? '';
              return searchText.isEmpty || name.contains(searchText);
            }).toList();
            if(searchText.isEmpty){
              final phoneProducts = snapshot.data!.docs;
            }else{
              phoneProducts=filteredProducts;
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: phoneProducts.length,
              itemBuilder: (context, index) {
                final product = phoneProducts[index];
                final data = product.data() as Map<String, dynamic>;

                bool reverse = index.isEven;
                String base64Image = data["imageBase64"].split(',').last;
                Uint8List imageBytes = base64Decode(base64Image);
                bool isFavorite = favoriteIds.contains(data["id"]);                String docId = product.id;

                return Stack(
                  children: [


                    Container(
                      margin: EdgeInsets.only(
                          left: 20, right: index == 10 ? 20 : 0),
                      height: 240,
                      width: 200,
                      child: GestureDetector(
                        onTap: () {
                          // nav
                        },
                        child: Card(

                          child: Padding(
                            padding: const EdgeInsets.only(top: 20.0),
                            child: Column(
                              children: [

                                Text("${data["name"]}",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Spacer(),
                                Row(
                                  children: [
                                    Spacer(),
                                    Text(
                                      '${(data["originalPrice"] as double).floor()}\$',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                    SizedBox(width: 5,),
                                    Text("\$${data["price"]}",
                                      style: TextStyle(color: Colors.green),
                                    ),
                                    Spacer(),
                                    Container(
                                      width: 50, height: 50,
                                      child: Card(
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20)
                                        ),
                                        child: InkWell
                                          (onTap: ()async {
                                          final uid = FirebaseAuth.instance.currentUser?.uid;
                                          if (uid == null) return;

                                          final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
                                          final userDoc = await userRef.get();

                                          final List<dynamic> cart = userDoc.data()?['cart'] ?? [];

                                          final productId = data["id"];

                                          // Check if product already in cart
                                          final exists = cart.any((item) => item['productId'] == productId);

                                          if (!exists) {
                                            await userRef.update({
                                              'cart': FieldValue.arrayUnion([
                                                {'productId': productId, 'quantity': 1}
                                              ])
                                            });
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to cart!')));
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Already in cart.')));
                                          }

                                        },
                                            child: Icon(Icons.add)),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          elevation: 10,
                          margin: EdgeInsets.all(10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(45),
                                bottomRight: Radius.circular(15),
                                topRight: Radius.circular(45),
                                topLeft: Radius.circular(45),
                              )
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      top: reverse ? 50 : 50,
                      left: 5,
                      child: GestureDetector(

                        onTap: () {
                          final specs = data["specs"] as Map<String, dynamic>?;

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductPage(
                                name: data["name"],
                                description: data["details"],
                                price: data["price"],
                                inStock: true,
                                numberofreview: data["numReviews"],
                                dateinstock: data["stockCount"],
                                warranty: data["warranty"],
                                productID: data["id"],
                                specs: specs!,
                                image: imageBytes,
                              ),
                            ),
                          );


                          // final specs = data["specs"] as Map<String, dynamic>?;
                          // showDialog(
                          //   context: context,
                          //   builder: (_) => AlertDialog(
                          //     title: Text('${data["name"]}'),
                          //     content: Container(
                          //       width: 200,
                          //       height: 200,
                          //       child: Stack(
                          //         children: [
                          //           SingleChildScrollView(
                          //             padding: EdgeInsets.only(bottom: 50),
                          //             child: Column(
                          //               crossAxisAlignment: CrossAxisAlignment.start,
                          //               children: [
                          //                 Container(
                          //                   width: 150,
                          //                   height: 150,
                          //                   child: Image.memory(
                          //                     imageBytes,
                          //                     fit: BoxFit.contain,
                          //                   ),
                          //                 ),
                          //                 SizedBox(height: 10),
                          //                 Text("${data["details"]}"),
                          //                 SizedBox(height: 10),
                          //                 Text('${data["price"]}\$', style: TextStyle(color: Colors.green)),
                          //                 SizedBox(height: 10),
                          //                 Row(
                          //                   children: [
                          //                     Text('numReviews :'.tr),
                          //                     Text('${data["numReviews"]}'),
                          //                   ],
                          //                 ),
                          //                 SizedBox(height: 10),
                          //                 Row(
                          //                   children: [
                          //                     Text('stockCount :'.tr),
                          //                     Text('${data["stockCount"]}'),
                          //                   ],
                          //                 ),
                          //                 SizedBox(height: 10),
                          //                 Row(
                          //                   children: [
                          //                     Text('warranty : '.tr),
                          //                     Text('${data["warranty"]}'),
                          //                   ],
                          //                 ),
                          //                 SizedBox(height: 10),
                          //                 if (specs != null)
                          //                   ...specs.entries.map((entry) {
                          //                     return Row(
                          //                       children: [
                          //                         Text("${entry.key}:".tr),
                          //                         Text(" ${entry.value}"),
                          //                       ],
                          //                     );
                          //                   }).toList()
                          //                 else
                          //                   Text("No specs available".tr),
                          //                 Positioned(
                          //                   bottom: 0,
                          //                   left: 0,
                          //                   right: 0,
                          //                   child: ElevatedButton(
                          //                     style: ElevatedButton.styleFrom(backgroundColor:Theme.of(context).cardTheme.color,),
                          //                     onPressed: () async {
                          //                       final uid = FirebaseAuth.instance.currentUser?.uid;
                          //                       if (uid == null) return;
                          //
                          //                       final userRef = FirebaseFirestore.instance.collection('users').doc(uid);
                          //                       final userDoc = await userRef.get();
                          //
                          //                       final List<dynamic> cart = userDoc.data()?['cart'] ?? [];
                          //
                          //                       final productId = data["id"];
                          //
                          //                       // Check if product already in cart
                          //                       final exists = cart.any((item) => item['productId'] == productId);
                          //
                          //                       if (!exists) {
                          //                         await userRef.update({
                          //                           'cart': FieldValue.arrayUnion([
                          //                             {'productId': productId, 'quantity': 1}
                          //                           ])
                          //                         });
                          //                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to cart!'.tr)));
                          //                       } else {
                          //                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Already in cart.'.tr)));
                          //                       }
                          //
                          //                       Navigator.pop(context);
                          //                     },
                          //                     child: Text("Buy Now".tr, style: TextStyle(color: Colors.white70)),
                          //                   ),
                          //
                          //                 ),
                          //               ],
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //     ),
                          //     actions: [
                          //       TextButton(
                          //         onPressed: () => Navigator.pop(context),
                          //         child: Text('Close'.tr,),
                          //       ),
                          //     ],
                          //   ),
                          // );
                        },
                        child: Container(
                          width: 120,
                          height: 120,
                          child: Image.memory(
                            imageBytes,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      top: 50,
                      right: 20,
                      child: _favoriteLoading[data["id"]] == true
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : IconButton(
                        icon: Icon(
                          size: 40,
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.white,
                        ),
                        onPressed: () async {
                          setState(() {
                            _favoriteLoading[data["id"]] = true;
                          });

                          try {
                            final uid = FirebaseAuth.instance.currentUser?.uid;
                            if (uid == null) return;

                            final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

                            if (isFavorite) {
                              // Remove from favorites
                              await userRef.update({
                                'favorites': FieldValue.arrayRemove([data["id"]])
                              });
                            } else {
                              // Add to favorites
                              await userRef.update({
                                'favorites': FieldValue.arrayUnion([data["id"]])
                              });
                            }

                            // Update local state
                            setState(() {
                              if (isFavorite) {
                                favoriteIds.remove(data["id"]);
                              } else {
                                favoriteIds.add(data["id"]);
                              }
                              _favoriteLoading[data["id"]] = false;
                            });

                          } catch (e) {
                            setState(() {
                              _favoriteLoading[data["id"]] = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error updating favorites')),
                            );
                            print("Error updating favorites: $e");
                          }
                        },
                      ),
                    ),
                    if (isAdmin)
                      Positioned(
                        bottom: 80,
                        right: 10,
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.orange),
                              onPressed: () {
                                // Navigate to edit page and pass product data
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditProductPage(productId: product.id, productData: data),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                bool confirm = await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text("Delete Product"),
                                    content: Text("Are you sure you want to delete this product?"),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                                      TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Confirm")),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  await FirebaseFirestore.instance.collection('products').doc(product.id).delete();
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Product deleted")));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            );
          },
        )

      ),
    );
  }
}
