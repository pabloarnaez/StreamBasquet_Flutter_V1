import 'package:flutter/material.dart';

abstract final class SbRadius {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 24;
  static const double full = 999;

  static const smallBorder = BorderRadius.all(Radius.circular(small));
  static const mediumBorder = BorderRadius.all(Radius.circular(medium));
  static const largeBorder = BorderRadius.all(Radius.circular(large));
  static const extraLargeBorder = BorderRadius.all(Radius.circular(extraLarge));
  static const fullBorder = BorderRadius.all(Radius.circular(full));
}
