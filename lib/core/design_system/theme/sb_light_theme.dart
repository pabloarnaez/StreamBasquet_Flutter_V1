import 'package:flutter/material.dart';

import '../foundations/sb_colors.dart';
import '../foundations/sb_typography.dart';
import 'sb_component_themes.dart';

abstract final class SbLightTheme {
  static ThemeData build() {
    final colors = SbColors.lightColorScheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: SbTypography.textTheme(Brightness.light),
      filledButtonTheme: SbComponentThemes.filledButton(colors),
      outlinedButtonTheme: SbComponentThemes.outlinedButton(colors),
      inputDecorationTheme: SbComponentThemes.inputDecoration(colors),
      cardTheme: SbComponentThemes.card(colors),
    );
  }
}
