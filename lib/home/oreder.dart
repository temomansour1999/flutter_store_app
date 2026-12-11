import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:store2/home.dart';
import 'package:http/http.dart' as http;

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  String? _fcmToken;






  Future<void> _getFCMToken() async {
    _fcmToken = await _firebaseMessaging.getToken();
    // _fcmToken = "dsf6RGALgoS1rYxMxHNgkU:APA91bGBMyKSeU0s7FLVi_oMCwd5fFisBirN3sIr7gLKs1N7_uOULcULVCj6sg7kPrd6wK7eL2Ws06CBgVEuKWpSJKpJSNv22IfQ1vBWFPQ3W1ud0BkKpIA";

    print("------------------------------------------FCM Token: $_fcmToken");
  }

  myrequestPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }


  Future<void> _sendNotificationwithtopic(String title, String messagebody ,String Topic) async {


    // Replace with your actual values
    const projectId = 'testflutterprject';
    const accessToken = ''; // From gcloud auth

    final url = Uri.parse(
      'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
    );

    final headers = {
      'Authorization': 'Bearer $accessToken',
      'Content-Type': 'application/json',
    };

    final body = {
      'message': {
        'topic': Topic,
        'notification': {
          'title': '$title',
          'body': "$messagebody",
        },
        "data" :{
          'id':'12',
          'name':'tammam',
          'age' :'28',
          'type':'chat'
        }
      },
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Notification sent successfully! $title $messagebody')),
        );
      } else {
        throw Exception('Failed to send notification: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
      print(e.toString());

    }
  }
  void getinit() async{
    /////////////////// tobic to send genral notificarion without token
    FirebaseMessaging.instance.subscribeToTopic("tammam");


    RemoteMessage? initMessage= await FirebaseMessaging.instance.getInitialMessage();
    if(initMessage!=null){
      if (initMessage!.data["type"] == "chat") {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => MyHomePage()));
      }
    }
  }

  List<Map<String, dynamic>> cartItems = [];
  double total = 0.0;
  bool isLoading = true;

  String userName = '';
  String userEmail = '';
  String phone = '';
  final addressController = TextEditingController();

  @override
  void initState() {
    getinit();/// when the app are tirminateed the app recive notifivcation
    myrequestPermission();
    _getFCMToken();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      if(message != null){
        print("------------------------------------");
        print(message.notification?.title);
        print(message.notification?.body);
        print(message.data);

        print("------------------------------------");
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.rightSlide,
          title: '${message.notification?.title}',
          desc: "${message.notification?.body}.",
          body: Text("${message.data["id"]}+${message.data["name"]}+${message.data["age"]}"),
        ).show();
      }
    });/// when the app are background the app recive notifivcation

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if(message.data["type"]=="chat") {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => MyHomePage()));
      } // void _handleMessage(RemoteMessage message){
      //   if(message.data["age"]=="25"){
      //     Navigator.push(context, MaterialPageRoute(builder: (context)=>Chat()));
      //   }
      // }

    });
    super.initState();
    fetchCartData();
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  Future<void> fetchCartData() async {
    setState(() => isLoading = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final userData = userDoc.data();

    userName = userData?['name'] ?? '';
    userEmail = userData?['email'] ?? '';
    phone = userData?['phone'] ?? '';
    addressController.text = userData?['address'] ?? '';

    final List<dynamic> cart = userData?['cart'] ?? [];
    List<Map<String, dynamic>> items = [];
    double sum = 0.0;

    for (var item in cart) {
      final productSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('id', isEqualTo: item['productId'])
          .limit(1)
          .get();

      if (productSnapshot.docs.isNotEmpty) {
        final productData = productSnapshot.docs.first.data();
        final quantity = item['quantity'] ?? 1;
        final price = productData['price'] ?? 0;
        sum += price * quantity;

        items.add({
          'productId': productData['id'],
          'name': productData['name'],
          'price': price,
          'quantity': quantity,
          'imageBase64': productData['imageBase64'],
        });
      }
    }

    setState(() {
      cartItems = items;
      total = sum;
      isLoading = false;
    });
  }

  Future<void> placeOrder(String status ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final orderData = {
      'userId': uid,
      'userName': userName,
      'userEmail': userEmail,
      'phone': phone,
      'address': addressController.text.trim(), // ← Use updated address
      'orderedAt': Timestamp.now(),
      'totalAmount': total,
      'status': status,
      'products': cartItems,
    };

    await FirebaseFirestore.instance.collection('orders2').add(orderData);

    // Clear the cart
    await FirebaseFirestore.instance.collection('users').doc(uid).update({'cart': []});

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Order placed successfully!".tr)));

    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=>MyHomePage()));

    _sendNotificationwithtopic("hi", " subscripers" , "tammam");

  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      appBar: AppBar(title: Text("Review & Place Order".tr)),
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
          : cartItems.isEmpty
          ? Container(
          decoration:  BoxDecoration(
            gradient: LinearGradient(

              colors: [baseColor!, second], // Green Gradient Example
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Center(child: Text("Your cart is empty.".tr)))
          : Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
                    children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Shipping Address".tr, style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Enter delivery address".tr,
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return ListTile(
                    leading: Image.memory(base64Decode(item['imageBase64'].split(',').last)),
                    title: Text(item['name']),
                    subtitle: Row(
                      children: [
                        Text(
                          "Qty:".tr,
                        ),
                        Text(
                          "${item['quantity']} • \$${(item['price'] * item['quantity']).toStringAsFixed(2)}",
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Text("Total ".tr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("\$${total.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, color: Colors.green)),
                  Spacer(),

                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            duration: Duration(seconds: 6),
                            content: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [baseColor, second],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: Offset(2, 4),
                                  )
                                ],
                              ),
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Lottie Animation at the top
                                  Lottie.asset(
                                    "assets/lottie/payment.json",
                                    width: 200,
                                    height: 200,
                                    repeat: true,
                                  ),
                                  SizedBox(height: 12),
                                  // Title
                                  Text(
                                    "Choose Payment Method".tr,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  // Buttons side by side
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                            placeOrder('pending');
                                          },
                                          icon: Icon(Icons.attach_money, size: 18),
                                          label: Text("Cash".tr, overflow: TextOverflow.ellipsis),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                            textStyle: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                            // PayPal logic here...
                                          },
                                          icon: Icon(Icons.payment, size: 18),
                                          label: Text("PayPal", overflow: TextOverflow.ellipsis),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                            textStyle: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      );

                    },
                    child: Text("Place Order".tr),
                  )


                ],
              ),
            )
                    ],
                  ),
          ),
    );
  }
}
