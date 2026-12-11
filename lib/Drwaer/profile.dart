import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:image_picker/image_picker.dart';

import '../components/buttombar.dart';
import '../home.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  File? _pickedImage;
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool isEditing = false;
  String address = '';

  // Future<void> _getLocationAndSetAddress() async {
  //   bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //   if (!serviceEnabled) {
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text("Location services are disabled."),
  //     ));
  //     return;
  //   }
  //
  //   LocationPermission permission = await Geolocator.checkPermission();
  //   if (permission == LocationPermission.denied) {
  //     permission = await Geolocator.requestPermission();
  //     if (permission == LocationPermission.denied) {
  //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //         content: Text("Location services are disabled."),
  //       ));
  //       return;
  //     }
  //   }
  //
  //   if (permission == LocationPermission.deniedForever) {
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text("Location services are disabled."),
  //     ));
  //     return;
  //   }
  //
  //    position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high);
  //
  //   List<Placemark> placemarks = await placemarkFromCoordinates(
  //       position!.latitude, position!.longitude);
  //
  //   if (placemarks.isNotEmpty) {
  //     final place = placemarks[0];
  //     final fullAddress = "${place.street}, ${place.locality}, ${place.country}";
  //     setState(() => address = fullAddress);
  //
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text("Location set to: $fullAddress"),
  //     ));
  //   }
  // }


  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final uid = user.uid;
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton( shape: CircleBorder(),onPressed: (){
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=>MyHomePage()));

      },child: Icon(Icons.home,color: Colors.white70,),),
      bottomNavigationBar: BottomBar(),
      appBar: AppBar(title: Text("Profile".tr)),
      body: Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection("users").doc(uid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return CircularProgressIndicator();

            final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

            // Load existing values
            nameController.text = data["name"] ?? "";
            phoneController.text = data["phone"] ?? "";
            addressController.text = data["address"] ?? "";
            final base64Image = data["profileImage"];
            final imageBytes = base64Image != null ? base64Decode(base64Image) : null;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    GestureDetector(
                      onTap: isEditing ? _pickImage : null,
                      child: GestureDetector(
                        onTap: () {
                          if (isEditing) {
                            _pickImage();
                          } else {
                            if (_pickedImage != null || imageBytes != null) {
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    child: Image(
                                      image: _pickedImage != null
                                          ? FileImage(_pickedImage!)
                                          : MemoryImage(imageBytes!) as ImageProvider,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: CircleAvatar(
                          radius: 100,
                          backgroundImage: _pickedImage != null
                              ? FileImage(_pickedImage!)
                              : (imageBytes != null
                              ? MemoryImage(imageBytes)
                              : null) as ImageProvider<Object>?,
                          child: (_pickedImage == null && imageBytes == null)
                              ? Icon(Icons.person, size: 40)
                              : null,
                        ),
                      ),

                    ),

                    SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Email".tr),

                        Text("${user.email}", style: TextStyle(fontSize: 16)),
                      ],
                    ),

                    SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(labelText: "Name".tr),
                      enabled: isEditing,
                    ),
                    TextFormField(
                      controller: phoneController,
                      decoration: InputDecoration(labelText: "Phone".tr),
                      enabled: isEditing,
                    ),
                    TextFormField(
                      controller: addressController,
                      decoration: InputDecoration(labelText: "Adrees".tr),
                      enabled: isEditing,
                    ),
                    // IconButton(
                    //   icon: Icon(Icons.location_on, color: Colors.teal),
                    //   onPressed: _getLocationAndSetAddress,
                    // ),

                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (isEditing) {
                          String? base64Image;
                          if (_pickedImage != null) {
                            final bytes = await _pickedImage!.readAsBytes();
                            base64Image = base64Encode(bytes);
                          }

                          FirebaseFirestore.instance.collection("users").doc(uid).set({
                            "uid": uid,
                            "email": user.email,
                            "name": nameController.text,
                            "phone": phoneController.text,
                            "address": addressController.text,
                            "createdAt": data["createdAt"] ?? FieldValue.serverTimestamp(),
                            if (base64Image != null) "profileImage": base64Image,
                          }, SetOptions(merge: true));
                        }

                        setState(() {
                          isEditing = !isEditing;
                          if (!isEditing) _pickedImage = null; // Clear image after save
                        });
                      },


                      child: Text(isEditing ? "Save".tr : "Edit".tr),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
