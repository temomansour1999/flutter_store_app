import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store2/home.dart';
import 'package:store2/onboarding/onboarding_screen.dart';

import 'Auth/Login.dart';
import 'Auth/SignIn.dart';
import 'Controller/themecontroller.dart';
import 'Drwaer/Auther.dart';
import 'Drwaer/Information.dart';
import 'Drwaer/Setting.dart';
import 'home/test.dart';
import 'local/lcoal.dart';
import 'local/lcoal_controller.dart';

SharedPreferences? sharedprefs;

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  sharedprefs = await SharedPreferences.getInstance();
  await Firebase.initializeApp();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroun);

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
   MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoading = true;
  bool _seenOnboarding = false;
  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool seen = prefs.getBool('seenOnboarding') ?? false;
    setState(() {
      _seenOnboarding = seen;
      _isLoading = false;
    });
  }

  @override
  void initState() {
    _checkOnboardingStatus();
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        print('==============================User is currently signed out!');
      } else {
        print('====================================User is signed in!');
      }
    });
    // TODO: implement initState
    super.initState();
  }
  @override

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    LocalController c = Get.put(LocalController());


    if (_isLoading) return  MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    final ThemeController themeController = Get.put(ThemeController());
    return Obx(() =>GetMaterialApp(
debugShowCheckedModeBanner: false,

      // theme: ThemeData(
      //     cardTheme: CardTheme(
      //       color: Colors.teal,),
      //     floatingActionButtonTheme: FloatingActionButtonThemeData(
      //         backgroundColor: Colors.teal
      //     ),
      //     bottomAppBarTheme: BottomAppBarTheme(
      //       color: Colors.teal,
      //     ),
      //     appBarTheme: AppBarTheme(
      //       color: Colors.teal,
      //       centerTitle: true,
      //     )),
      title: 'My Store App',
      routes: {
        "signup": (context) => Signin(),
        "login": (context) => Login(),
        "homepage": (context) => MyHomePage(),
        // "cats": (context) => AddCategory(),
      },

      locale: c.initialLocale,
      fallbackLocale: const Locale("En"),
      theme: themeController.currentTheme,
      darkTheme: themeController.currentTheme,
      themeMode: themeController.themeMode,

      translations: Mylocal(),

      home: _seenOnboarding   ? (FirebaseAuth.instance.currentUser != null &&
          FirebaseAuth.instance.currentUser!.emailVerified)
          ? MyHomePage()
          : Login() : OnboardingPage(),

    ));
  }
}

