import 'dart:math' as math;

/// Audio utility functions
class AudioUtils {
  /// Convert linear gain to decibels
  static double gainToDb(double gain) {
    return 20.0 * math.log(gain) / math.ln10;
  }

  /// Convert decibels to linear gain
  static double dbToGain(double db) {
    return math.pow(10.0, db / 20.0).toDouble();
  }

  /// Normalize audio data to range [-1.0, 1.0]
  static List<double> normalize(List<double> audioData) {
    if (audioData.isEmpty) return audioData;

    final peak = audioData.map((sample) => sample.abs()).reduce(math.max);
    if (peak == 0.0) return audioData;

    return audioData.map((sample) => sample / peak).toList();
  }

  /// Apply fade in/out to audio data
  static List<double> applyFade(
    List<double> audioData, {
    double fadeInDuration = 0.1,
    double fadeOutDuration = 0.1,
    double sampleRate = 44100.0,
  }) {
    if (audioData.isEmpty) return audioData;

    final result = List<double>.from(audioData);
    final fadeInSamples = (fadeInDuration * sampleRate).round();
    final fadeOutSamples = (fadeOutDuration * sampleRate).round();

    // Apply fade in
    for (int i = 0; i < math.min(fadeInSamples, result.length); i++) {
      final factor = i / fadeInSamples;
      result[i] *= factor;
    }

    // Apply fade out
    final startFadeOut = result.length - fadeOutSamples;
    for (int i = math.max(0, startFadeOut); i < result.length; i++) {
      final factor = (result.length - 1 - i) / fadeOutSamples;
      result[i] *= factor;
    }

    return result;
  }

  /// Calculate RMS (Root Mean Square) of audio data
  static double calculateRMS(List<double> audioData) {
    if (audioData.isEmpty) return 0.0;

    double sum = 0.0;
    for (final sample in audioData) {
      sum += sample * sample;
    }

    return math.sqrt(sum / audioData.length);
  }

  /// Generate silence (zeros)
  static List<double> generateSilence(int numSamples) {
    return List.filled(numSamples, 0.0);
  }

  /// Mix two audio signals
  static List<double> mixAudio(
    List<double> audio1,
    List<double> audio2, {
    double gain1 = 1.0,
    double gain2 = 1.0,
  }) {
    final maxLength = math.max(audio1.length, audio2.length);
    final result = <double>[];

    for (int i = 0; i < maxLength; i++) {
      final sample1 = i < audio1.length ? audio1[i] * gain1 : 0.0;
      final sample2 = i < audio2.length ? audio2[i] * gain2 : 0.0;
      result.add(sample1 + sample2);
    }

    return result;
  }
}
