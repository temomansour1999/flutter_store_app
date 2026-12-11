import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class LocalController extends GetxController {
  late Locale initialLocale;

  @override
  void onInit() {
    String? langCode = sharedprefs?.getString("lang");
    if (langCode != null) {
      initialLocale = Locale(langCode);
    } else {
      initialLocale = Get.deviceLocale ?? Locale("en");
    }
    super.onInit();
  }

  void changeLanguage(String langCode) {
    Locale locale = Locale(langCode);
    sharedprefs?.setString("lang", langCode);
    Get.updateLocale(locale);
  }
}
