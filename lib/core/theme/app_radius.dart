import 'package:flutter/material.dart';

/// Radius tokens for the Stream Básquet design system.
///
/// Provides a consistent border radius scale with named presets
/// and helper methods.
class AppRadius {
  AppRadius._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double full = 999;

  static const BorderRadius small = BorderRadius.all(Radius.circular(8));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(14));
  static const BorderRadius large = BorderRadius.all(Radius.circular(24));

  static BorderRadiusGeometry all(double radius) =>
      BorderRadius.circular(radius);

  static BorderRadiusGeometry top(double radius) =>
      BorderRadius.vertical(top: Radius.circular(radius));

  static BorderRadiusGeometry bottom(double radius) =>
      BorderRadius.vertical(bottom: Radius.circular(radius));
}
