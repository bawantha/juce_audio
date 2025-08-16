import 'dart:math' as math;

/// Frequency analysis utilities
class FrequencyAnalyzer {
  /// Perform a simple FFT-like frequency analysis
  static List<double> analyzeFrequencies(
    List<double> audioData, {
    int fftSize = 512,
    double sampleRate = 44100.0,
  }) {
    // Simplified frequency analysis - in reality this would use FFT
    final frequencies = <double>[];
    final step = audioData.length ~/ fftSize;

    for (int i = 0; i < fftSize; i++) {
      double magnitude = 0.0;
      final startIndex = i * step;

      if (startIndex < audioData.length) {
        final endIndex = math.min(startIndex + step, audioData.length);
        for (int j = startIndex; j < endIndex; j++) {
          magnitude += audioData[j].abs();
        }
        magnitude /= (endIndex - startIndex);
      }

      frequencies.add(magnitude);
    }

    return frequencies;
  }

  /// Get frequency bin center frequency
  static double binToFrequency(int bin, int fftSize, double sampleRate) {
    return bin * sampleRate / fftSize;
  }

  /// Get frequency bin from frequency
  static int frequencyToBin(double frequency, int fftSize, double sampleRate) {
    return (frequency * fftSize / sampleRate).round();
  }

  /// Convert frequency to musical note
  static String frequencyToNote(double frequency) {
    final notes = [
      'C',
      'C#',
      'D',
      'D#',
      'E',
      'F',
      'F#',
      'G',
      'G#',
      'A',
      'A#',
      'B',
    ];
    final a4 = 440.0;
    final c0 = a4 * math.pow(2, -4.75);

    if (frequency <= 0) return 'N/A';

    final h = 12 * (math.log(frequency / c0) / math.ln2);
    final octave = (h / 12).floor();
    final n = (h % 12).round();

    return '${notes[n]}$octave';
  }

  /// Calculate peak frequency in audio data
  static double findPeakFrequency(List<double> audioData, double sampleRate) {
    final frequencies = analyzeFrequencies(audioData, sampleRate: sampleRate);

    double maxMagnitude = 0.0;
    int maxIndex = 0;

    for (int i = 0; i < frequencies.length; i++) {
      if (frequencies[i] > maxMagnitude) {
        maxMagnitude = frequencies[i];
        maxIndex = i;
      }
    }

    return binToFrequency(maxIndex, frequencies.length * 2, sampleRate);
  }
}
