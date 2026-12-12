import 'package:flutter/services.dart';

/// Haptics gated by the Tactile Feedback and Success Vibration settings.
class Haptics {
  static bool tactile = true;
  static bool success = true;

  static void light() {
    if (tactile) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (tactile) HapticFeedback.mediumImpact();
  }

  static void heavy() {
    if (tactile) HapticFeedback.heavyImpact();
  }

  static void blocked() {
    if (tactile) HapticFeedback.selectionClick();
  }

  static void solved() {
    if (success) HapticFeedback.heavyImpact();
  }
}
