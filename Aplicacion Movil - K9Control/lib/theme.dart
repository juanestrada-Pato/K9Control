import 'package:flutter/material.dart';

const k9Blue = Color(0xFF102D91);
const k9Orange = Color(0xFFFA5A03);
const k9Background = Color(0xFFF2F3F6);
const k9Text = Color(0xFF303238);

ThemeData buildK9Theme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: k9Background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: k9Blue,
      primary: k9Blue,
      secondary: k9Orange,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: k9Blue,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: k9Orange,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(color: k9Blue, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: k9Blue, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: k9Blue, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: k9Text),
      bodyMedium: TextStyle(color: k9Text),
    ),
  );
}
