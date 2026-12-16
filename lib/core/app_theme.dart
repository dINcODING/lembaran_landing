import 'package:flutter/material.dart';

abstract final class AppColors {
  static const canvas = Color(0xFFFFFFFF);
  static const ink = Color(0xFF19171C);
  static const muted = Color(0xFF65616B);
  static const border = Color(0xFFE9E6EB);
  static const mulberry = Color(0xFF79254A);
  static const pink = Color(0xFFF8E8EF);
  static const lilac = Color(0xFFEEE8FF);
  static const vermilion = Color(0xFFD94D35);
  static const black = Color(0xFF111014);
}

ThemeData buildLembaranTheme() {
  const body = TextStyle(
    fontFamily: 'Manrope',
    color: AppColors.ink,
    height: 1.5,
  );
  const display = TextStyle(
    fontFamily: 'Fraunces',
    color: AppColors.ink,
    height: 1.06,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.8,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mulberry,
      primary: AppColors.mulberry,
      surface: AppColors.canvas,
      brightness: Brightness.light,
    ),
    fontFamily: 'Manrope',
    textTheme: const TextTheme(
      displayLarge: display,
      displayMedium: display,
      displaySmall: display,
      headlineLarge: display,
      headlineMedium: display,
      headlineSmall: display,
      titleLarge: body,
      titleMedium: body,
      titleSmall: body,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: body,
      labelLarge: body,
      labelMedium: body,
      labelSmall: body,
    ),
    dividerColor: AppColors.border,
    focusColor: AppColors.lilac,
    splashFactory: InkRipple.splashFactory,
  );
}
