import 'package:flutter/material.dart';

abstract final class SbTypography {
  static TextStyle display(TextTheme theme) => theme.displayLarge!;
  static TextStyle headline(TextTheme theme) => theme.headlineLarge!;
  static TextStyle title(TextTheme theme) => theme.titleLarge!;
  static TextStyle body(TextTheme theme) => theme.bodyLarge!;
  static TextStyle label(TextTheme theme) => theme.labelLarge!;

  static TextTheme textTheme(Brightness brightness) {
    final color =
        brightness == Brightness.dark
            ? const Color(0xFFF8F9FA)
            : const Color(0xFF212529);
    final base =
        brightness == Brightness.dark
            ? Typography.material2021().white
            : Typography.material2021().black;

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 40,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: color,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: color,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        color: color,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  static TextStyle numericDisplay(BuildContext context) {
    return display(Theme.of(context).textTheme).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w800,
    );
  }
}
