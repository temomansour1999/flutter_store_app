import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'CusmeTheme.dart';

enum ThemeColor { teal, purple, red, blue, normal }

class ThemeController extends GetxController {
  var isDark = false.obs;
  var selectedColor = ThemeColor.teal.obs;

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  ThemeData get currentTheme {
    return getTheme(selectedColor.value, isDark.value);
  }

  @override
  void onInit() {
    super.onInit();
    loadThemePreferences();
  }

  void toggleThemeMode() async {
    isDark.value = !isDark.value;
    Get.changeThemeMode(themeMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDark.value);
  }

  void setColor(ThemeColor color) async {
    selectedColor.value = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeColor', color.index);
  }

  Future<void> loadThemePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDark.value = prefs.getBool('isDark') ?? false;
    int colorIndex = prefs.getInt('themeColor') ?? ThemeColor.teal.index;
    selectedColor.value = ThemeColor.values[colorIndex];
    Get.changeThemeMode(themeMode);
  }

  ThemeData getTheme(ThemeColor color, bool darkMode) {
    switch (color) {
      case ThemeColor.normal:
        return darkMode ? MyTheme.black : MyTheme.white;
      case ThemeColor.teal:
        return darkMode ? MyTheme.tealDark : MyTheme.tealLight;
      case ThemeColor.purple:
        return darkMode ? MyTheme.purpleDark : MyTheme.purpleLight;
      case ThemeColor.red:
        return darkMode ? MyTheme.redDark : MyTheme.redLight;
      case ThemeColor.blue:
        return darkMode ? MyTheme.blueDark : MyTheme.blueLight;
    }
  }
}
