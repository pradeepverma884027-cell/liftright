// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Oscilloscope workbench palette (PRD design plan, direction A).
class Scope {
  static const bg = Color(0xFF0D1117);
  static const surface = Color(0xFF161B22);
  static const surface2 = Color(0xFF21262D);
  static const text = Color(0xFFE6EDF3);
  static const muted = Color(0xFF7D8590);
  static const accent = Color(0xFF39FF14); // trigger / threshold only
  static const line = Color(0xFF30363D);
  static const warn = Color(0xFFFFB300);
  static const error = Color(0xFFFF4D4D);
  static const flex = Color(0xFFFF7A59);
  static const asym = Color(0xFF58A6FF);
  static const speed = Color(0xFFE3B341);
  static const rep = Color(0xFF3FB950);
  static const mono = 'monospace';
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Scope.accent,
      onPrimary: Colors.black,
      secondary: Scope.asym,
      surface: Scope.surface,
      onSurface: Scope.text,
      error: Scope.error,
    ),
    scaffoldBackgroundColor: Scope.bg,
    dividerColor: Scope.line,
    useMaterial3: true,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Scope.bg,
      foregroundColor: Scope.text,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: Scope.mono,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Scope.text,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Scope.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Scope.line),
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(
          fontFamily: Scope.mono,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        foregroundColor: Scope.text,
        side: const BorderSide(color: Scope.line),
        textStyle: const TextStyle(
          fontFamily: Scope.mono,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

const monoStyle = TextStyle(fontFamily: Scope.mono, color: Scope.text);
const labelStyle = TextStyle(
  fontFamily: Scope.mono,
  color: Scope.muted,
  fontSize: 12,
  letterSpacing: 1.0,
);
