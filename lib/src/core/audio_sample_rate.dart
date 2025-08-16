/// Common audio sample rates and utilities
class AudioSampleRate {
  /// Common sample rates used in audio applications
  static const double telephone = 8000.0;
  static const double wideband = 16000.0;
  static const double lowQuality = 22050.0;
  static const double cdQuality = 44100.0;
  static const double professional = 48000.0;
  static const double highDefinition = 88200.0;
  static const double ultraHD = 96000.0;
  static const double studioMaster = 192000.0;

  /// Get all standard sample rates
  static List<double> get standardRates => [
    telephone,
    wideband,
    lowQuality,
    cdQuality,
    professional,
    highDefinition,
    ultraHD,
    studioMaster,
  ];

  /// Get a description for a sample rate
  static String getDescription(double sampleRate) {
    switch (sampleRate) {
      case telephone:
        return 'Telephone Quality (8 kHz)';
      case wideband:
        return 'Wideband Audio (16 kHz)';
      case lowQuality:
        return 'Low Quality Music (22.05 kHz)';
      case cdQuality:
        return 'CD Quality (44.1 kHz)';
      case professional:
        return 'Professional Audio (48 kHz)';
      case highDefinition:
        return 'High Definition (88.2 kHz)';
      case ultraHD:
        return 'Ultra HD (96 kHz)';
      case studioMaster:
        return 'Studio Master (192 kHz)';
      default:
        return '${sampleRate.toStringAsFixed(1)} Hz';
    }
  }

  /// Check if a sample rate is standard
  static bool isStandard(double sampleRate) {
    return standardRates.contains(sampleRate);
  }

  /// Get the nearest standard sample rate
  static double getNearestStandard(double sampleRate) {
    double nearest = standardRates.first;
    double minDiff = (sampleRate - nearest).abs();

    for (final rate in standardRates) {
      final diff = (sampleRate - rate).abs();
      if (diff < minDiff) {
        minDiff = diff;
        nearest = rate;
      }
    }

    return nearest;
  }

  /// Convert samples to time duration
  static double samplesToSeconds(int samples, double sampleRate) {
    return samples / sampleRate;
  }

  /// Convert time duration to samples
  static int secondsToSamples(double seconds, double sampleRate) {
    return (seconds * sampleRate).round();
  }

  /// Convert milliseconds to samples
  static int millisecondsToSamples(double milliseconds, double sampleRate) {
    return ((milliseconds / 1000.0) * sampleRate).round();
  }

  /// Convert samples to milliseconds
  static double samplesToMilliseconds(int samples, double sampleRate) {
    return (samples / sampleRate) * 1000.0;
  }

  /// Get the Nyquist frequency (maximum representable frequency)
  static double getNyquistFrequency(double sampleRate) {
    return sampleRate / 2.0;
  }

  /// Check if a frequency can be accurately represented at this sample rate
  static bool canRepresentFrequency(double frequency, double sampleRate) {
    return frequency <= getNyquistFrequency(sampleRate);
  }

  /// Calculate the sample rate ratio between two rates
  static double getSampleRateRatio(double fromRate, double toRate) {
    return toRate / fromRate;
  }

  /// Check if sample rate conversion is needed
  static bool needsConversion(double fromRate, double toRate) {
    return (fromRate - toRate).abs() > 0.1; // Allow small tolerance
  }

  /// Get quality description based on sample rate
  static String getQualityDescription(double sampleRate) {
    if (sampleRate <= 11025) return 'Very Low';
    if (sampleRate <= 22050) return 'Low';
    if (sampleRate <= 44100) return 'Standard';
    if (sampleRate <= 48000) return 'High';
    if (sampleRate <= 96000) return 'Very High';
    return 'Ultra High';
  }

  /// Calculate storage requirements per second (in bytes) for uncompressed audio
  static int getBytesPerSecond(
    double sampleRate,
    int channels,
    int bitsPerSample,
  ) {
    return (sampleRate * channels * (bitsPerSample / 8)).round();
  }

  /// Calculate file size for uncompressed audio
  static int getFileSize(
    double sampleRate,
    int channels,
    int bitsPerSample,
    double durationSeconds,
  ) {
    return (getBytesPerSecond(sampleRate, channels, bitsPerSample) *
            durationSeconds)
        .round();
  }
}
