import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:lottie/lottie.dart';
import 'package:get/get.dart';

import '../components/Buttons.dart';
import '../components/logo.dart';
import '../components/textformfiield.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController EmailController = TextEditingController();
  TextEditingController PasswordController = TextEditingController();
bool isloading=false;
  Future signInWithGoogle() async {
    // Trigger the authentication flow
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      return;
    }
    // Obtain the auth details from the request
    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication;

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );

    // Once signed in, return the UserCredential
    await FirebaseAuth.instance.signInWithCredential(credential);
    Navigator.of(context).pushNamedAndRemoveUntil("homepage", (route) => false);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    return Scaffold(
      body:  isloading ? Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(child:  Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Lottie.asset("assets/lottie/Admin.json", height: 250)),

            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LinearPercentIndicator(
                  width: 170.0,
                  animation: true,
                  animationDuration: 1000,
                  lineHeight: 20.0,
                  leading: Icon(Icons.login,
                      // color: Colors.white
                  ),
                  trailing: Icon(Icons.account_box_rounded,
                      // color: Colors.white
                  ),
                  percent: 0.2,
                  center: Text("20.0%"),
                  linearStrokeCap: LinearStrokeCap.butt,
                  progressColor: Colors.teal,
                ),
              ],
            ),
          ],
        ),),
      ):Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Form(
              key: formState,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [


                  Center(child: Lottie.asset("assets/lottie/start.json", height: 250)),

                  const SizedBox(
                    height: 30,
                  ),
                   Text(
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                    "login".tr,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                   Text(
                    "Login into the app".tr,
                    // style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                   Text(
                    "Email".tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  CustomTextFormField(
                    validator: (val) {
                      if (val == "") {
                        return "Cant be empty";
                      }
                    },
                    name: "Email",
                    controller: EmailController,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                   Text(
                    "Password".tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  CustomTextFormField(
                    validator: (val) {
                      if (val == "") {
                        return "Cant be empty";
                      }
                    },
                    name: "Password".tr,
                    controller: PasswordController,
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  InkWell(
                    onTap: () async {
                      if (EmailController.text == "") {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.infoReverse,
                          animType: AnimType.rightSlide,
                          title: 'Reset Password'.tr,
                          desc: "Enter Your Email To Reset the apssword".tr,
                        ).show();
                        return;
                      }

                      try {
                        await FirebaseAuth.instance.setLanguageCode('en');
                        await FirebaseAuth.instance.sendPasswordResetEmail(
                            email: EmailController.text);
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.success,
                          animType: AnimType.rightSlide,
                          title: 'Reset Password'.tr,
                          desc:
                          "we send you email check it to reset your password".tr,
                        ).show();
                      } catch (e) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.error,
                          animType: AnimType.rightSlide,
                          title: 'Reset Password'.tr,
                          desc:
                          "Email not found".tr,
                        ).show();

                      }
                    },
                    child: Container(
                      alignment: Alignment.bottomRight,
                      child:  Text(
                        textAlign: TextAlign.end,
                        "Forget your Password".tr,
                        style: TextStyle(fontSize: 14, color: Colors.blue),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            CustmsButtons(
              label: "login",
              onPress: () async {
                if (formState.currentState!.validate()) {
                  try {

                    isloading=true;
                    setState(() {

                    });
                    final credential =
                        await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: EmailController.text,
                      password: PasswordController.text,
                    );
                    isloading=false;

                    // نجاح الدخول
                    if (credential.user!.emailVerified) {
                      isloading=false;
                      setState(() {

                      });
                      Navigator.of(context).pushReplacementNamed("homepage");
                    } else {
                      isloading=false;
                      setState(() {

                      });
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.error,
                        animType: AnimType.rightSlide,
                        title: 'Login Failed'.tr,
                        desc: "Validate your account".tr,
                      ).show();
                    }
                  } on FirebaseAuthException catch (e) {
                    isloading=false;
                    setState(() {

                    });
                    if (e.code == 'user-not-found') {
                      print("No user found for that email.");
                    } else if (e.code == 'wrong-password') {
                      print("Wrong password provided for that user.");
                    } else {
                      print("User name or password is worng.");
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.error,
                        animType: AnimType.rightSlide,
                        title: 'Login Failed'.tr,
                        desc: "User name or password is worng.".tr,
                      ).show();
                    }
                  }
                } else {
                  isloading=false;
                  setState(() {

                  });
                  print("Empty Fiedl");
                }
              },
            ),
            const SizedBox(
              height: 30,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(45)),
                  ),
                  child:
                  IconButton(
                    icon: FaIcon(FontAwesomeIcons.google,color: Colors.teal,),
                    onPressed: () {
                      signInWithGoogle();
                    },
                  ),

                ),
                SizedBox(width: 10,),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(45)),
                  ),
                  child:
                  IconButton(
                    icon: FaIcon(FontAwesomeIcons.facebook,color: Colors.teal,),
                    onPressed: () {
                      signInWithGoogle();
                    },
                  ),

                ),
                SizedBox(width: 10,),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(45)),
                  ),
                  child:
                  IconButton(
                    icon: FaIcon(FontAwesomeIcons.github,color: Colors.teal,),
                    onPressed: () {
                      signInWithGoogle();
                    },
                  ),

                ),
                SizedBox(width: 10,),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(45)),
                  ),
                  child:
                  IconButton(
                    icon: FaIcon(FontAwesomeIcons.x,color: Colors.teal,),
                    onPressed: () {
                      signInWithGoogle();
                    },
                  ),

                ),
                SizedBox(width: 10,),

              ],
            ),

            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Dont have Acoont ?".tr),
                MaterialButton(
                  textColor: Colors.cyan,
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, "signup");
                  },
                  child:  Text(
                    "Sign in now".tr,
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
