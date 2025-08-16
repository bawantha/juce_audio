import 'dart:math' as math;
import '../../juce_audio_platform_interface.dart';

/// Oscillator waveform types
enum OscillatorType { sine, square, sawtooth, triangle, noise }

/// Oscillator for generating audio waveforms
class Oscillator {
  OscillatorType _type;
  double _amplitude;
  double _phase;

  Oscillator({
    OscillatorType type = OscillatorType.sine,
    this.frequency = 440.0,
    double amplitude = 0.5,
    double phase = 0.0,
  }) : _type = type,
       _amplitude = amplitude,
       _phase = phase;

  /// Get the current oscillator type
  OscillatorType get type => _type;

  /// Set the oscillator type
  Future<void> setType(OscillatorType type) async {
    _type = type;
    await JuceAudioPlatform.instance.setOscillatorType(type.name);
  }

  /// Current frequency in Hz
  double frequency;

  /// Get the current amplitude (0.0 to 1.0)
  double get amplitude => _amplitude;

  /// Set the amplitude (0.0 to 1.0)
  set amplitude(double amp) {
    _amplitude = amp.clamp(0.0, 1.0);
  }

  /// Get the current phase (0.0 to 1.0)
  double get phase => _phase;

  /// Set the phase (0.0 to 1.0)
  set phase(double ph) {
    _phase = ph % 1.0;
  }

  /// Generate a single sample at the current settings
  double generateSample(double sampleRate, int sampleIndex) {
    final time = sampleIndex / sampleRate;
    final phaseRadians = 2.0 * 3.14159265359 * (frequency * time + _phase);

    double sample;
    switch (_type) {
      case OscillatorType.sine:
        sample = _generateSine(phaseRadians);
        break;
      case OscillatorType.square:
        sample = _generateSquare(phaseRadians);
        break;
      case OscillatorType.sawtooth:
        sample = _generateSawtooth(phaseRadians);
        break;
      case OscillatorType.triangle:
        sample = _generateTriangle(phaseRadians);
        break;
      case OscillatorType.noise:
        sample = _generateNoise();
        break;
    }

    return sample * _amplitude;
  }

  double _generateSine(double phaseRadians) {
    return math.sin(phaseRadians);
  }

  double _generateSquare(double phaseRadians) {
    return math.sin(phaseRadians) >= 0.0 ? 1.0 : -1.0;
  }

  double _generateSawtooth(double phaseRadians) {
    final normalizedPhase = (phaseRadians / (2.0 * math.pi)) % 1.0;
    return 2.0 * normalizedPhase - 1.0;
  }

  double _generateTriangle(double phaseRadians) {
    final normalizedPhase = (phaseRadians / (2.0 * math.pi)) % 1.0;
    return normalizedPhase < 0.5
        ? 4.0 * normalizedPhase - 1.0
        : 3.0 - 4.0 * normalizedPhase;
  }

  double _generateNoise() {
    return (math.Random().nextDouble() * 2.0) - 1.0;
  }

  /// Get standard musical note frequencies
  static const Map<String, double> noteFrequencies = {
    'C4': 261.63,
    'C#4': 277.18,
    'D4': 293.66,
    'D#4': 311.13,
    'E4': 329.63,
    'F4': 349.23,
    'F#4': 369.99,
    'G4': 392.00,
    'G#4': 415.30,
    'A4': 440.00,
    'A#4': 466.16,
    'B4': 493.88,
  };

  /// Convert MIDI note number to frequency
  static double midiToFrequency(int midiNote) {
    return 440.0 * math.pow(2.0, (midiNote - 69) / 12.0);
  }

  /// Convert frequency to MIDI note number
  static int frequencyToMidi(double frequency) {
    return (69 + 12 * (math.log(frequency / 440.0) / math.ln2)).round();
  }
}
