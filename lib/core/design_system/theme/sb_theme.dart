import 'package:flutter/material.dart';

import 'sb_dark_theme.dart';
import 'sb_light_theme.dart';

abstract final class SbTheme {
  static final ThemeData light = SbLightTheme.build();
  static final ThemeData dark = SbDarkTheme.build();
}
