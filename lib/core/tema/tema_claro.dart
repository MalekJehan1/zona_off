import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

ThemeData criarTemaClaro() {
  const CoresJogo cores = CoresJogo.claro;

  const ColorScheme esquema = ColorScheme.light(
    primary: Color(0xFF7B5CFF),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFFF6B5B),
    onSecondary: Color(0xFFFFFFFF),
    tertiary: Color(0xFF22C993),
    onTertiary: Color(0xFF2B2140),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF2B2140),
    onSurfaceVariant: Color(0xFF6F6690),
    outline: Color(0xFFECE6F7),
    error: Color(0xFFE04A3A),
    onError: Color(0xFFFFFFFF),
  );

  final TextTheme texto = TextTheme(
    headlineMedium: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 26.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
      height: 1.1,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 20.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: cores.corTinta,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 15.0,
      fontWeight: FontWeight.w600,
      color: cores.corTinta,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Nunito',
      fontSize: 14.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Nunito',
      fontSize: 12.0,
      fontWeight: FontWeight.w700,
      color: cores.corTintaSuave,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: esquema,
    scaffoldBackgroundColor: cores.corFundo,
    fontFamily: 'Nunito',
    textTheme: texto,
    extensions: const <ThemeExtension<dynamic>>[cores],
  );
}
