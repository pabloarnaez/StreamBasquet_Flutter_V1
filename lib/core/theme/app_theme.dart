import 'package:flutter/material.dart';

import '../design_system/theme/sb_theme.dart';

/// AppTheme expone temas claros y oscuros listos para usar.
class AppTheme {
  AppTheme._();

  static final ThemeData light = SbTheme.light;
  static final ThemeData dark = SbTheme.dark;
}
