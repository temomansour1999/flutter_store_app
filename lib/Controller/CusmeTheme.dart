// CusmeTheme.dart
import 'package:flutter/material.dart';

class MyTheme {
  // Teal
  static final ThemeData white = ThemeData.light().copyWith(
    scaffoldBackgroundColor: Color.fromRGBO(232, 208, 208, 1.0), // 👈 background color of pages
    bottomAppBarTheme: BottomAppBarTheme(
        color : Color.fromRGBO(198, 157, 157, 1.0),
    ),
    cardTheme: CardTheme(color:Color.fromRGBO(232, 208, 208, 1.0)),
    appBarTheme: AppBarTheme(color:Color.fromRGBO(232, 208, 208, 1.0)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Color.fromRGBO(198, 157, 157, 1.0)),
    drawerTheme: DrawerThemeData(backgroundColor: Color.fromRGBO(232, 208, 208, 0.5)),
  );

  static final ThemeData black = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.black12, // 👈 background color of pages
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.black
    ),
    cardTheme: CardTheme(color: Colors.black),
    appBarTheme: AppBarTheme(color: Colors.black, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.black),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.black38),
  );
  static final ThemeData tealLight = ThemeData.light().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.teal
    ),
    cardTheme: CardTheme(color: Colors.teal),
    appBarTheme: AppBarTheme(color: Colors.teal, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.teal),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.teal.shade100),
    scaffoldBackgroundColor: Colors.teal.shade100, // 👈 background color of pages
  );

  static final ThemeData tealDark = ThemeData.dark().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.teal.shade900
    ),
    cardTheme: CardTheme(color: Colors.teal.shade900),
    appBarTheme: AppBarTheme(color: Colors.teal.shade900, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.teal.shade800),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.teal.shade800),
    scaffoldBackgroundColor: Colors.teal, // 👈 background color of pages

  );


  // Purple
  static final ThemeData purpleLight = ThemeData.light().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.purple
    ),
    cardTheme: CardTheme(color: Colors.purple),
    appBarTheme: AppBarTheme(color: Colors.purple, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.purple),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.purple.shade100),
    scaffoldBackgroundColor: Colors.purple.shade100, // 👈 background color of pages

  );

  static final ThemeData purpleDark = ThemeData.dark().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.purple.shade900
    ),
    cardTheme: CardTheme(color: Colors.purple.shade900),
    appBarTheme: AppBarTheme(color: Colors.purple.shade900, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.purple.shade800),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.purple.shade800),


  );

  // Red
  static final ThemeData redLight = ThemeData.light().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.red
    ),
    cardTheme: CardTheme(color: Colors.red),
    appBarTheme: AppBarTheme(color: Colors.red, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.red),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.red.shade100),
    scaffoldBackgroundColor: Colors.red.shade100, // 👈 background color of pages

  );

  static final ThemeData redDark = ThemeData.dark().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.red.shade900
    ),
    cardTheme: CardTheme(color: Colors.red.shade900),
    appBarTheme: AppBarTheme(color: Colors.red.shade900, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.red.shade800),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.red.shade800),
    scaffoldBackgroundColor: Colors.red.shade900, // 👈 background color of pages

  );

  // Blue
  static final ThemeData blueLight = ThemeData.light().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.blue
    ),
    cardTheme: CardTheme(color: Colors.blue),
    appBarTheme: AppBarTheme(color: Colors.blue, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.blue),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.blue.shade100),
    scaffoldBackgroundColor: Colors.blue.shade100, // 👈 background color of pages

  );

  static final ThemeData blueDark = ThemeData.dark().copyWith(
    bottomAppBarTheme: BottomAppBarTheme(
        color: Colors.blue.shade900
    ),
    cardTheme: CardTheme(color: Colors.blue.shade900),
    appBarTheme: AppBarTheme(color: Colors.blue.shade900, centerTitle: true),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Colors.blue.shade800),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.blue.shade800),
    scaffoldBackgroundColor: Colors.blue.shade900, // 👈 background color of pages

  );
}
