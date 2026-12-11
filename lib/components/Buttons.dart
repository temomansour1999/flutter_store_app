import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustmsButtons extends StatelessWidget {
  final void Function()? onPress;

  const CustmsButtons({super.key, required this.label, this.onPress});
final String label;
  @override
  Widget build(BuildContext context) {
    return  MaterialButton(
      color: Theme.of(context).cardTheme.color?.withOpacity(0.2),
      height: 50,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50)),
      onPressed: onPress,
      child: Text("${label}".tr),
      // color: Colors.teal[200],
    );
  }
}
