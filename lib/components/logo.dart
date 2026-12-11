import 'package:flutter/material.dart';

class CustemLogoAuth extends StatelessWidget {
  const CustemLogoAuth({super.key, required this.logoname});
final String logoname;
  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.center,
        width: 90,
        height: 90,
        decoration: BoxDecoration(
            color: Colors.grey[200], borderRadius: BorderRadius.circular(70)),
        child: Image.asset(
          logoname,
          height: 80,
        ));
  }
}
