import 'package:flutter/material.dart';

import '../foundations/sb_colors.dart';
import '../foundations/sb_typography.dart';
import 'sb_component_themes.dart';

abstract final class SbDarkTheme {
  static ThemeData build() {
    final colors = SbColors.darkColorScheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: SbTypography.textTheme(Brightness.dark),
      filledButtonTheme: SbComponentThemes.filledButton(colors),
      outlinedButtonTheme: SbComponentThemes.outlinedButton(colors),
      inputDecorationTheme: SbComponentThemes.inputDecoration(colors),
      cardTheme: SbComponentThemes.card(colors),
    );
  }
}
