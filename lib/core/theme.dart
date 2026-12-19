import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF080D18);
  static const surface = Color(0xFF111827);
  static const card = Color(0xFF172235);
  static const blue = Color(0xFF2997FF);
  static const teal = Color(0xFF00D6C9);
  static const text = Color(0xFFF5F7FA);
  static const text2 = Color(0xFF94A3B8);
  static const error = Color(0xFFFF5252);
  static const ok = Color(0xFF20C997);
  static const warn = Color(0xFFFFB020);
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.blue,
      secondary: C.teal,
      surface: C.surface,
      error: C.error,
      onSurface: C.text,
    ),
    textTheme: base.textTheme.apply(bodyColor: C.text, displayColor: C.text),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.surface,
      indicatorColor: C.blue.withValues(alpha: 0.18),
      labelTextStyle: WidgetStatePropertyAll(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
