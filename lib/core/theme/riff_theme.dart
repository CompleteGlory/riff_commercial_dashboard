import 'package:flutter/material.dart';

// ── Brand colours ─────────────────────────────────────────────────────────────
class RC {
  RC._();

  static const black      = Color(0xFF1A1A1A);
  static const blackDeep  = Color(0xFF0D0D0D);
  static const blackCard  = Color(0xFF252525);
  static const accent     = Color(0xFFC6FF00);   // electric lime — primary CTA
  static const accentDim  = Color(0xFFD4FF4D);
  static const surface    = Color(0xFFF6F4F0);   // warm off-white (from Riff brand)
  static const white      = Color(0xFFFFFFFF);
  static const grey50     = Color(0xFFF9F9F9);
  static const grey100    = Color(0xFFF0F0F0);
  static const grey200    = Color(0xFFE4E4E4);
  static const grey400    = Color(0xFFAAAAAA);
  static const grey600    = Color(0xFF6B6B6B);
  static const grey800    = Color(0xFF3A3A3A);
  static const error      = Color(0xFFFF4444);
  static const success    = Color(0xFF00C853);
  static const info       = Color(0xFF2979FF);

  // sidebar
  static const sidebarBg        = Color(0xFF141414);
  static const sidebarItemActive = Color(0xFF252525);
  static const sidebarText      = Color(0xFFAAAAAA);
  static const sidebarTextActive = Color(0xFFFFFFFF);
}

// ── App theme ─────────────────────────────────────────────────────────────────
ThemeData riffTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'GeneralSans',
  colorScheme: ColorScheme.light(
    primary: RC.black,
    onPrimary: RC.white,
    secondary: RC.accent,
    onSecondary: RC.black,
    surface: RC.surface,
    error: RC.error,
  ),
  scaffoldBackgroundColor: RC.surface,
  appBarTheme: const AppBarTheme(
    backgroundColor: RC.black,
    foregroundColor: RC.white,
    elevation: 0,
    titleTextStyle: TextStyle(
      fontFamily: 'GeneralSans',
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: RC.white,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: RC.accent,
      foregroundColor: RC.black,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(
        fontFamily: 'GeneralSans',
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: RC.black,
      side: const BorderSide(color: RC.grey200, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: RC.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey200),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.grey200),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.black, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: RC.error),
    ),
    labelStyle: const TextStyle(color: RC.grey600, fontFamily: 'GeneralSans'),
    hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
  ),
  cardTheme: CardThemeData(
    color: RC.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: RC.grey200),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),
);
