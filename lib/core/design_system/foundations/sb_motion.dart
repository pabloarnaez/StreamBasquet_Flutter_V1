import 'package:flutter/material.dart';

abstract final class SbMotion {
  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve standardCurve = Curves.easeInOutCubic;
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;

  static Duration effectiveDuration(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? instant : duration;
  }
}
