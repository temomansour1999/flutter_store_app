import 'package:flutter/material.dart';

class CustomTextFormFieldAddingCategory extends StatelessWidget {
  const CustomTextFormFieldAddingCategory({super.key, required this.name, required this.controller,required this.validator});
final String name ;
 final  String? Function(String?)? validator;
final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return  TextFormField(
      validator: validator,
      controller: controller,
      decoration: InputDecoration(

          hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
          hintText: name,
          contentPadding:
          EdgeInsets.symmetric(vertical: 2, horizontal: 10),
          fillColor: Colors.grey[100],
          filled: true,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.grey)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: Colors.grey))),
    );
  }
}
