import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Haptic feedback utility for premium feel
class HapticUtils {
  static bool _hapticsEnabled = true;

  static void setEnabled(bool enabled) {
    _hapticsEnabled = enabled;
  }

  /// Light impact - for buttons, selections
  static Future<void> lightImpact() async {
    if (!_hapticsEnabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Medium impact - for important actions
  static Future<void> mediumImpact() async {
    if (!_hapticsEnabled) return;
    await HapticFeedback.mediumImpact();
  }

  /// Heavy impact - for significant events
  static Future<void> heavyImpact() async {
    if (!_hapticsEnabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Selection click - for toggles, tabs
  static Future<void> selectionClick() async {
    if (!_hapticsEnabled) return;
    await HapticFeedback.selectionClick();
  }

  /// Success vibration pattern
  static Future<void> success() async {
    if (!_hapticsEnabled) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(pattern: [0, 50, 50, 50], intensities: [0, 128, 0, 255]);
    } else {
      await HapticFeedback.mediumImpact();
    }
  }

  /// Error vibration pattern
  static Future<void> error() async {
    if (!_hapticsEnabled) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(pattern: [0, 100, 50, 100], intensities: [0, 255, 0, 255]);
    } else {
      await HapticFeedback.heavyImpact();
    }
  }

  /// Notification vibration
  static Future<void> notification() async {
    if (!_hapticsEnabled) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(duration: 100, amplitude: 128);
    } else {
      await HapticFeedback.mediumImpact();
    }
  }

  /// Soft tap for subtle interactions
  static Future<void> softTap() async {
    if (!_hapticsEnabled) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(duration: 10, amplitude: 64);
    } else {
      await HapticFeedback.selectionClick();
    }
  }
}
