import 'package:flutter/material.dart';

import '../foundations/sb_elevation.dart';
import '../foundations/sb_radius.dart';
import '../foundations/sb_spacing.dart';

abstract final class SbComponentThemes {
  static FilledButtonThemeData filledButton(ColorScheme colors) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: SbSpacing.md),
        shape: const RoundedRectangleBorder(
          borderRadius: SbRadius.mediumBorder,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButton(ColorScheme colors) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: SbSpacing.md),
        side: BorderSide(color: colors.outline),
        shape: const RoundedRectangleBorder(
          borderRadius: SbRadius.mediumBorder,
        ),
      ),
    );
  }

  static InputDecorationTheme inputDecoration(ColorScheme colors) {
    return InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer,
      contentPadding: const EdgeInsets.all(SbSpacing.md),
      border: const OutlineInputBorder(borderRadius: SbRadius.mediumBorder),
      enabledBorder: OutlineInputBorder(
        borderRadius: SbRadius.mediumBorder,
        borderSide: BorderSide(color: colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: SbRadius.mediumBorder,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    );
  }

  static CardThemeData card(ColorScheme colors) {
    return CardThemeData(
      color: colors.surface,
      elevation: SbElevation.low,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: SbRadius.largeBorder),
    );
  }
}
