import 'dart:math' as math;

/// Decibel conversion utilities
class DecibelConverter {
  /// Minimum decibel value to prevent log(0)
  static const double minDb = -100.0;

  /// Convert linear gain (0.0 to 1.0) to decibels
  static double gainToDecibels(double gain) {
    if (gain <= 0.0) return minDb;
    return 20.0 * math.log(gain) / math.ln10;
  }

  /// Convert decibels to linear gain
  static double decibelsToGain(double decibels) {
    if (decibels <= minDb) return 0.0;
    return math.pow(10.0, decibels / 20.0).toDouble();
  }

  /// Convert RMS level to decibels
  static double rmsToDecibels(double rms) {
    return gainToDecibels(rms);
  }

  /// Convert peak level to decibels
  static double peakToDecibels(double peak) {
    return gainToDecibels(peak);
  }

  /// Get a human-readable decibel string
  static String decibelString(double decibels, {int precision = 1}) {
    if (decibels <= minDb) return '-∞ dB';
    return '${decibels.toStringAsFixed(precision)} dB';
  }

  /// Get a human-readable gain string
  static String gainString(double gain, {int precision = 3}) {
    return gain.toStringAsFixed(precision);
  }
}
