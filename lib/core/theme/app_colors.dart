import 'package:flutter/material.dart';

/// Paleta inspirada en el look móvil de Chaturbate (Light/Dark),
/// adaptada a la app del Taller.
///
/// Importante:
/// - NO usar estos colores directamente en widgets (salvo casos puntuales).
/// - Preferir Theme.of(context).colorScheme / textTheme.
///   Así Light/Dark funciona sin cambiar el diseño.
class AppColors {
  AppColors._();

  // Brand / acentos
  static const brandBlue = Color(0xFF0C6A93);
  static const brandBlueSoft = Color(0xFF2F85AC);
  static const brandOrange = Color(0xFFF47321);
  static const brandYellow = Color(0xFFF0BD22);

  // Light
  static const lightBg = Color(0xFFF5F7FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFEAF2F6);
  static const lightBorder = Color(0xFFD4DEE6);
  static const lightText = Color(0xFF0F172A);
  static const lightMuted = Color(0xFF475569);

  // Dark (azul/gris profundo)
  static const darkBg = Color(0xFF1E2B35);
  static const darkBar = Color(0xFF24323D);
  static const darkSurface = Color(0xFF273845);
  static const darkSurfaceAlt = Color(0xFF22313D);
  static const darkBorder = Color(0xFF324553);
  static const darkText = Color(0xFFF3F6FA);
  static const darkMuted = Color(0xFFB6C1CB);

  // Estado
  static const danger = Color(0xFFE57373);
  static const success = Color(0xFF81C784);
}
