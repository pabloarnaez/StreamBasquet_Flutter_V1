import 'package:flutter/material.dart';

abstract final class SbColors {
  static const primary = Color(0xFF0066FF);
  static const secondary = Color(0xFFFF7A00);
  static const success = Color(0xFF1F8A4C);
  static const warning = Color(0xFFB85C00);
  static const error = Color(0xFFC62828);
  static const info = Color(0xFF0077B6);

  static const surface = Color(0xFFFFFFFF);
  static const surfaceContainer = Color(0xFFF1F3F5);
  static const surfaceElevated = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF212529);
  static const textSecondary = Color(0xFF5C6670);
  static const textDisabled = Color(0xFF6C757D);
  static const border = Color(0xFFD5DADF);
  static const borderStrong = Color(0xFF868E96);
  static const disabled = Color(0xFFADB5BD);

  static const darkSurface = Color(0xFF121212);
  static const darkSurfaceContainer = Color(0xFF242424);
  static const darkSurfaceElevated = Color(0xFF2D2D2D);
  static const darkTextPrimary = Color(0xFFF8F9FA);
  static const darkTextSecondary = Color(0xFFC5CBD1);
  static const darkTextDisabled = Color(0xFF868E96);
  static const darkBorder = Color(0xFF495057);
  static const darkBorderStrong = Color(0xFFADB5BD);

  static ColorScheme lightColorScheme() {
    return ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: error,
    ).copyWith(
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceElevated,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: borderStrong,
    );
  }

  static ColorScheme darkColorScheme() {
    return ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: const Color(0xFF8AB4FF),
      secondary: const Color(0xFFFFB067),
      surface: darkSurface,
      error: const Color(0xFFFFB4AB),
    ).copyWith(
      surfaceContainer: darkSurfaceContainer,
      surfaceContainerHigh: darkSurfaceElevated,
      onSurface: darkTextPrimary,
      onSurfaceVariant: darkTextSecondary,
      outline: darkBorder,
      outlineVariant: darkBorderStrong,
    );
  }
}
