import 'package:flutter/material.dart';
import 'colors.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: mocha800,
      secondary: terra500,
      surface: warmWhite,
      onPrimary: warmWhite,
      onSecondary: warmWhite,
      onSurface: charcoal,
    ),
    scaffoldBackgroundColor: blush50,
    fontFamily: 'Georgia',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: warmWhite,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontFamily: 'Georgia', fontSize: 34, fontWeight: FontWeight.bold, color: charcoal, height: 1.2),
      displayMedium: TextStyle(fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.bold, color: charcoal),
      headlineLarge: TextStyle(fontFamily: 'Georgia', fontSize: 22, fontWeight: FontWeight.w600, color: charcoal),
      headlineMedium: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.w600, color: charcoal),
      titleLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: charcoal),
      titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: charcoal),
      bodyLarge: TextStyle(fontSize: 15, color: charcoal, height: 1.5),
      bodyMedium: TextStyle(fontSize: 13, color: charcoal, height: 1.5),
      bodySmall: TextStyle(fontSize: 12, color: midGray),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 1.5, color: midGray),
    ),
  );
}
