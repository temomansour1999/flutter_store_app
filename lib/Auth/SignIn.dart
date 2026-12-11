import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../components/Buttons.dart';
import '../components/logo.dart';
import '../components/textformfiield.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SigninState();
}

class _SigninState extends State<Signin> {
  TextEditingController UserNameController = TextEditingController();

  TextEditingController EmailController = TextEditingController();
  TextEditingController PasswordController = TextEditingController();
  GlobalKey<FormState> formState = GlobalKey<FormState>();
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

        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
            Form(
              key: formState,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                  ),
                  Center(child: Lottie.asset("assets/lottie/start.json", height: 200)),

                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "signup".tr,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    "signup into the app".tr,
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "User Name".tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  CustomTextFormField(
                    validator: (val) {
                      if (val == "") {
                        return "Cant be empty";
                      }
                    },
                    name: "Your full name".tr,
                    controller: UserNameController,
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    "Email".tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  CustomTextFormField(
                    validator: (val) {
                      if (val == "") {
                        return "Cant be empty";
                      }
                    },
                    name: "Email".tr,
                    controller: EmailController,
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    "Password".tr,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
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
                  SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 30,
            ),
            CustmsButtons(
              label: "Sigin".tr,
              onPress: () async {
                if (formState.currentState!.validate()) {
                  try {
                    final credential = await FirebaseAuth.instance
                        .createUserWithEmailAndPassword(
                      email: EmailController.text,
                      password: PasswordController.text,
                    );
                    FirebaseAuth.instance.currentUser!.sendEmailVerification();
                    Navigator.pushReplacementNamed(context, "login");

                  } on FirebaseAuthException catch (e) {
                    if (e.code == 'weak-password') {
                      print('The password provided is too weak.');
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.error,
                        animType: AnimType.rightSlide,
                        title: 'Sigin Failed'.tr,
                        desc: "The password provided is too weak.".tr,
                      ).show();
                    } else if (e.code == 'email-already-in-use') {
                      print('The account already exists for that email.');
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.error,
                        animType: AnimType.rightSlide,
                        title: 'Sigin Failed'.tr,
                        desc: "The account already exists for that email.".tr,
                      ).show();
                    }
                  } catch (e) {
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.error,
                      animType: AnimType.rightSlide,
                      title: 'Sigin Failed'.tr,
                      desc: "${e.toString()}",
                    ).show();
                    print(e);
                  }
                }
              },
            ),
            SizedBox(
              height: 30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already have Acoont ?".tr),
                MaterialButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, "login");
                  },
                  child: Text(
                    "Login now".tr,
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
