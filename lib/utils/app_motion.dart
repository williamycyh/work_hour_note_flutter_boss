import 'package:flutter/material.dart';

/// Motion tokens and helpers that respect the system reduce-motion setting.
abstract final class AppMotion {
  static const Duration instant = Duration.zero;
  static const Duration micro = Duration(milliseconds: 120);
  static const Duration short = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 320);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration normal) =>
      reduceMotion(context) ? instant : normal;

  static Duration staggerDelay(BuildContext context, int index) {
    if (reduceMotion(context)) return instant;
    final capped = index.clamp(0, 6);
    return Duration(milliseconds: 40 * capped);
  }
}
