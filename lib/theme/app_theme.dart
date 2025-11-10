// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

/// Build the global theme used across the app.
/// Colors chosen to resemble the sample: dark navy + gold accents.
ThemeData buildAppTheme() {
  const primaryNavy = Color(0xFF0D1B2A);
  const gold = Color(0xFFDAA520);
  const surface = Color(0xFFF7F7F9);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: gold,
    brightness: Brightness.light,
    primary: gold,
    secondary: gold,
    surface: surface,
    background: surface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryNavy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: primaryNavy,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: Colors.black,
        shape: const StadiumBorder(),
        minimumSize: const Size(88, 40),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: gold, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),

    // NOTE:
    // Some Flutter versions show a confusing "CardThemeData" type in the error.
    // To stay compatible, we won't override cardTheme explicitly.
    // If you really want custom cards, uncomment below; it works on most channels.
    //
    // cardTheme: const CardTheme(
    //   clipBehavior: Clip.antiAlias,
    //   surfaceTintColor: Colors.white,
    //   margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    //   elevation: 0.5,
    // ),
  );
}
