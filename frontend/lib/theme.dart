import 'package:flutter/material.dart';

// Paleta do app (tema escuro).
const Color kFundo = Color(0xFF0A0C17);
const Color kSuperficie = Color(0xFF141930);
const Color kSuperficieAlta = Color(0xFF1C2342);
const Color kLinha = Color(0xFF2A3358);
const Color kPrimaria = Color(0xFF8B7CF8);
const Color kSecundaria = Color(0xFF3DD6D0);
const Color kTexto = Color(0xFFEEF1FF);
const Color kTextoSuave = Color(0xFF9CA8CC);
const Color kSucesso = Color(0xFF34D399);
const Color kAlerta = Color(0xFFFBBF24);
const Color kErro = Color(0xFFFB7185);

ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: kPrimaria,
    brightness: Brightness.dark,
  ).copyWith(
    primary: kPrimaria,
    onPrimary: Colors.white,
    secondary: kSecundaria,
    onSecondary: const Color(0xFF04201F),
    surface: kSuperficie,
    onSurface: kTexto,
    error: kErro,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: kFundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: kFundo,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: kTexto,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kFundo,
      labelStyle: const TextStyle(color: kTextoSuave),
      hintStyle: const TextStyle(color: Color(0xFF6F7CA3)),
      helperStyle: const TextStyle(color: kTextoSuave),
      counterStyle: const TextStyle(color: kTextoSuave),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kLinha),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kLinha),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kSecundaria, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kErro),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kErro, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: const BorderSide(color: kLinha),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    sliderTheme: SliderThemeData(
      activeTrackColor: kSecundaria,
      inactiveTrackColor: kSuperficieAlta,
      thumbColor: kSecundaria,
      overlayColor: kSecundaria.withOpacity(0.18),
      valueIndicatorColor: kSuperficieAlta,
      valueIndicatorTextStyle: const TextStyle(color: kTexto),
    ),
  );
}
