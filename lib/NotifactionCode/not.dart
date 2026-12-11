import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';
import 'package:store2/home.dart';


class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}


class _NotificationPageState extends State<NotificationPage> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  String? _fcmToken;
  bool _isSending = false;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();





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


    setState(() => _isSending = true);
    await Future.delayed(Duration(seconds: 5));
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

    } finally {
      setState(() => _isSending = false);
    }
  }


  // to get data form the received message notification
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


    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Container(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Notification Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _bodyController,
                decoration: const InputDecoration(
                  labelText: 'Notification Message',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),


              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isSending ? null : (){
                  FirebaseMessaging.instance.subscribeToTopic("tammam");

                },
                child: _isSending
                    ? CircularProgressIndicator()
                    : Text('Subsicrip '),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isSending ? null : (){
                  FirebaseMessaging.instance.unsubscribeFromTopic("tammam");

                },
                child: _isSending
                    ? CircularProgressIndicator()
                    : Text('unSubsicrip'),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isSending ? null : (){
                  _sendNotificationwithtopic("hi", " subscripers" , "tammam");
                },
                child: _isSending
                    ? CircularProgressIndicator()
                    : Text('Send Notification with topic '),
              ),

            ],
          ),
        ),
      ),

    );
  }
}
