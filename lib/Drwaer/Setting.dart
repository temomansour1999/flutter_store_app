// In Setting.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/themecontroller.dart';
import '../local/lcoal_controller.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  String selectedLangCode = Get.locale?.languageCode.toUpperCase() ?? 'EN';
  final themeController = Get.find<ThemeController>();

  final Map<String, String> languages = {
    "AR": "Arabic",
    "EN": "English",
    "ES": "Español",
    "DE": "Deutsch",
    "FR": "Français",
    "RU": "Русский",
    "JA": "日本語",
    "ZH": "中文",
  };

  final Map<ThemeColor, Color> themeColors = {
    ThemeColor.normal: Colors.grey,
    ThemeColor.teal: Colors.teal,
    ThemeColor.purple: Colors.purple,
    ThemeColor.red: Colors.red,
    ThemeColor.blue: Colors.blue,
  };

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;
    LocalController controllerLang = Get.find();

    return Scaffold(
      appBar: AppBar(title: Text("Setting".tr)),
      body: Container(
        decoration:  BoxDecoration(
          gradient: LinearGradient(

            colors: [baseColor!, second], // Green Gradient Example
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
          children: [
            SizedBox(height: 10,),
            Text("Change the App Languge".tr,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),

            // Language Dropdown
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: DropdownButtonFormField<String>(
                value: selectedLangCode,
                decoration: InputDecoration(
                  labelText: 'Select Language'.tr,
                  border: OutlineInputBorder(),
                ),
                items: languages.entries.map((entry) {
                  return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value.tr),
                  );
                }).toList(),
                onChanged: (newLang) {
                  if (newLang != null) {
                    setState(() {
                      selectedLangCode = newLang;
                    });
                    controllerLang.changeLanguage(newLang);
                  }
                },
              ),
            ),
            SizedBox(height: 10,),
            Text("Change the App Mode".tr,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
            // Theme Mode Toggle
            Obx(() => GestureDetector(
              onTap: () {
                themeController.toggleThemeMode();
                Get.changeThemeMode(themeController.themeMode);
                Get.changeTheme(themeController.currentTheme);
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: 70,
                height: 40,
                padding: EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: themeController.isDark.value ? Colors.grey[800] : Colors.yellow[700],
                ),
                child: Stack(

                  children: [
                    AnimatedAlign(
                duration: Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                alignment: themeController.isDark.value   ? Alignment.centerRight
                    : Alignment.centerLeft,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: themeController.isDark.value
                                  ? Colors.indigo.withOpacity(0.6)
                                  : Colors.orange.withOpacity(0.6),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          themeController.isDark.value
                              ? Icons.nights_stay
                              : Icons.wb_sunny,
                          color: themeController.isDark.value
                              ? Colors.indigo
                              : Colors.orange,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),

            // Color Theme Selector
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text("Select Theme Color:", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Obx(() => Wrap(
              spacing: 10,
              children: themeColors.entries.map((entry) {
                final isSelected = themeController.selectedColor.value == entry.key;
                return GestureDetector(
                  onTap: () {
                    themeController.setColor(entry.key);
                    Get.changeTheme(themeController.currentTheme);
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entry.value,
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: entry.value.withOpacity(0.8),
                          spreadRadius: 4,
                          blurRadius: 10,
                          offset: Offset(0, 0),
                        ),
                      ]
                          : [],
                    ),
                    child: CircleAvatar(
                      backgroundColor: entry.value,
                      radius: isSelected ? 22 : 20,
                      child: CircleAvatar(
                        backgroundColor: Theme.of(context).cardColor,
                        radius: 18,
                        child: isSelected
                            ? Icon(Icons.check, color: Colors.white)
                            : SizedBox.shrink(),
                      ),
                    ),
                  ),

                );
              }).toList(),
            )),
          ],
        ),
      ),
    );
  }
}
