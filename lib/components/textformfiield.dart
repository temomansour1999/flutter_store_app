import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({super.key, required this.name, required this.controller,required this.validator});
final String name ;
 final  String? Function(String?)? validator;
final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return  TextFormField(
      validator: validator,
      controller: controller,
      decoration: InputDecoration(

          // hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
          hintText: name.tr,
          contentPadding:
          EdgeInsets.symmetric(vertical: 2, horizontal: 10),
          filled: true,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(
                  color: Colors.grey
              )),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.grey))),
    );
  }
}
