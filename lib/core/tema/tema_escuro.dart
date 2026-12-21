import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

ThemeData criarTemaEscuro() {
  const CoresJogo cores = CoresJogo.escuro;

  const ColorScheme esquema = ColorScheme.dark(
    primary: Color(0xFF22E6FF),
    onPrimary: Color(0xFF0B0920),
    secondary: Color(0xFFFF3CAC),
    onSecondary: Color(0xFFEEF0FF),
    tertiary: Color(0xFFB6FF3C),
    onTertiary: Color(0xFF0B0920),
    surface: Color(0xFF15122F),
    onSurface: Color(0xFFEEF0FF),
    onSurfaceVariant: Color(0xFF8B88B8),
    outline: Color(0xFF2E2862),
    error: Color(0xFFFF3CAC),
    onError: Color(0xFF0B0920),
  );

  final TextTheme texto = TextTheme(
    headlineMedium: TextStyle(
      fontFamily: 'Chakra Petch',
      fontSize: 24.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
      letterSpacing: 0.6,
      height: 1.1,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Chakra Petch',
      fontSize: 19.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
      letterSpacing: 0.5,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Chakra Petch',
      fontSize: 15.0,
      fontWeight: FontWeight.w600,
      color: cores.corTinta,
      letterSpacing: 0.5,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Chakra Petch',
      fontSize: 14.0,
      fontWeight: FontWeight.w700,
      color: cores.corTinta,
      letterSpacing: 0.8,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Inter',
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: cores.corTinta,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: cores.corTintaSuave,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: esquema,
    scaffoldBackgroundColor: cores.corFundo,
    fontFamily: 'Inter',
    textTheme: texto,
    extensions: const <ThemeExtension<dynamic>>[cores],
  );
}
