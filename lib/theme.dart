import 'package:flutter/material.dart';

const kRed = Color(0xFFD3112D);
const kMaroon = Color(0xFF5B0A1A);
const kSoft = Color(0xFFFDE3E6);
const kScreen = Color(0xFFFFF8F7);
const kInk = Color(0xFF2B1216);
const kMuted = Color(0xFF7D6A6D);
const kLine = Color(0xFFEFD9DB);
const kGreen = Color(0xFF2E9B6A);

ThemeData appTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: kLine),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kRed, primary: kRed),
    scaffoldBackgroundColor: kScreen,
    appBarTheme: const AppBarTheme(
      backgroundColor: kScreen,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: kRed, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kSoft,
    ),
  );
}
