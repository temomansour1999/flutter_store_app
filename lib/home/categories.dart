import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class Categories extends StatefulWidget {
  final Function(String) onCategorySelected;

  const Categories({super.key, required this.onCategorySelected});
  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  bool isloading = true;

  List<QueryDocumentSnapshot> data = [];

  void getdata() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection("Categories").orderBy("id")
        .get();
    data.addAll(snapshot.docs);
    for (var doc in data) {
      print("Fetched category: ${doc['name']}");
    }
    isloading = false;
    setState(() {});
  }


  int currentSelectedItem = 0;

  IconData getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case "phones":
        return Icons.phone_android;
      case "laptop":
        return Icons.laptop_mac;
      case "smartwatch":
        return Icons.watch;
      case "pc":
        return Icons.desktop_windows;
      case "mouses":
        return Icons.mouse;
      case "screens":
        return Icons.monitor;
      case "cables":
        return Icons.cable;
      default:
        return Icons.category;
    }
  }
@override
  void initState() {
  getdata();
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    int items = data.length;

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.only(top: 10),
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final category = data.elementAt(index)["name"];
            final iconData = getIconForCategory(category);

            return Stack(
              children: [
                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(
                          left: index == 0 ? 20 : 0, right: 20),
                      height: 90,
                      width: 90,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            currentSelectedItem = index;
                          });
                          widget.onCategorySelected(data[index]["name"]); // Pass selected category
                        },
                        child: Card(
                          color: index == currentSelectedItem
                              ? Colors.black.withOpacity(0.7)
                              : Colors.white70,
                          child: Icon(
                            iconData,
                            size: 30,
                            color: index == currentSelectedItem
                                ? Colors.white70
                                : Colors.black.withOpacity(0.7),
                          ),
                          elevation: 10,
                          margin: EdgeInsets.all(10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: 0,
                  child: Container(
                    margin: EdgeInsets.only(
                        left: index == 0 ? 20 : 0, right: 20),
                    width: 90,
                    child: Row(
                      children: [
                        Spacer(),
                        Text(
                          "${category}".tr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
