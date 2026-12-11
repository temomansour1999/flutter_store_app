import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../home.dart';
import '../home/Divces.dart';
import '../main.dart';

class About extends StatelessWidget {
  const About({super.key});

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

        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(child: Text(style: TextStyle(fontSize: 25),

              "Welcome to".tr
              )),
          Center(child: Text(style: TextStyle(fontSize: 40),
              "Tech Gens"
          )),
          Center(child: Text(
            '''your one‑stop destination for quality products and a seamless online shopping experience.

At [Tech Gens], we are passionate about bringing you the best products from trusted brands, offering great prices, and making your online shopping as convenient and enjoyable as possible.

Our mission is to deliver top‑quality products and exceptional customer service every step of the way. We value your trust and strive to create a seamless, safe, and enjoyable experience every time you shop with us.

Thank you for choosing [Tech Gens] — happy shopping! 🎁'''.tr,
            style: TextStyle(fontSize: 16.0, height: 1.5),
            textAlign: TextAlign.center, // Optional, if you want it centered
          ),),

        ],
      ),
      ),
      appBar: AppBar(
        title: Text("About Us".tr,),
      ),
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        onPressed: () {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => MyHomePage()));
        },
        child: Icon(
          Icons.home,
          color: Colors.white70,
        ),
      ),
    );
  }
}
//🛍️ About Us
//
//     Welcome to [Your Store Name] – your one‑stop destination for quality products and a seamless online shopping experience.
//
//     At [Your Store Name], we are passionate about bringing you the best products from trusted brands, offering great prices, and making your online shopping as convenient and enjoyable as possible.
//
//     Our mission is to deliver top‑quality products and exceptional customer service every step of the way. We value your trust and strive to create a seamless, safe, and enjoyable experience every time you shop with us.
//
//     Thank you for choosing [Your Store Name] — happy shopping! 🎁