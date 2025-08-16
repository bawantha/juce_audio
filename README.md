# JUCE Audio - Flutter Plugin

A comprehensive Flutter plugin for the JUCE audio framework, providing cross-platform audio processing, synthesis, effects, MIDI support, and audio visualization capabilities.

## Features

### 🎵 Core Audio Engine
- **Cross-platform audio processing** powered by JUCE C++ framework
- **Low-latency real-time audio** processing
- **Configurable sample rates** (8kHz to 192kHz)
- **Adjustable buffer sizes** for latency optimization
- **Audio device management** with device discovery

### 🎛️ Audio Effects
- **Reverb** - Multiple reverb types (room, hall, cathedral, ambient)
- **Delay** - Configurable delay time, feedback, and wet/dry mix
- **Distortion** - Overdrive, distortion, fuzz, and bit-crush effects
- **Chorus** - Rich chorus effects with rate and depth control
- **Compressor** - Dynamic range compression with threshold and ratio
- **Equalizer** - Multi-band EQ with frequency, gain, and Q controls
- **Filters** - Low-pass, high-pass, band-pass, and notch filters

### 🎹 Audio Synthesis
- **Oscillators** - Sine, square, sawtooth, triangle, and noise waveforms
- **Synthesizer** - Polyphonic synthesis engine
- **Sampler** - Audio sample playback and manipulation
- **ADSR Envelopes** - Attack, Decay, Sustain, Release envelope control

### 🎼 MIDI Support
- **MIDI device discovery** for inputs and outputs
- **Real-time MIDI message** handling
- **Note on/off events** with velocity control
- **MIDI-to-frequency conversion** utilities

### 📁 Audio File I/O
- **Multiple audio formats** - WAV, MP3, FLAC, OGG, AIFF
- **Audio file loading** and saving
- **Format conversion** capabilities
- **Metadata extraction**

### 📊 Audio Visualization
- **Real-time audio visualization** widgets
- **Spectrum analyzer** - FFT-based frequency analysis
- **Waveform display** - Time-domain audio visualization
- **Level meters** - Input/output level monitoring
- **Customizable UI components**

### 🎮 Audio Widgets
- **Audio player widget** - Complete audio playback controls
- **Audio recorder widget** - Recording functionality
- **Audio mixer widget** - Multi-channel mixing interface
- **Virtual keyboard widget** - Touch-responsive piano keyboard

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  juce_audio: ^1.0.0
```

Then run:

```bash
$ flutter pub get
```

## Platform Setup

### Android

Add these permissions to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### iOS

Add these keys to your `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs access to microphone for audio recording</string>
<key>NSDocumentsDirectoryUsageDescription</key>
<string>This app needs access to documents for audio file management</string>
```

## Quick Start

### 1. Initialize the Audio Engine

```dart
import 'package:juce_audio/juce_audio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize JUCE audio engine
  await JuceAudio.initialize();
  
  runApp(MyApp());
}
```

### 2. Basic Audio Processing

```dart
// Get audio engine instance
final audioEngine = JuceAudioEngine.instance;

// Configure audio settings
await audioEngine.setSampleRate(44100.0);
await audioEngine.setBufferSize(512);

// Start audio processing
await audioEngine.startAudioProcessing();
```

### 3. Add Audio Effects

```dart
// Create a reverb effect
final reverb = await Reverb.create(Reverb.cathedral);

// Create a delay effect
final delay = await Delay.create(DelayParameters.mediumDelay);

// Create distortion
final distortion = await Distortion.create(DistortionParameters.heavy);
```

### 4. Audio Synthesis

```dart
// Create an oscillator
final oscillator = Oscillator(
  type: OscillatorType.sine,
  frequency: 440.0,  // A4 note
  amplitude: 0.7,
);

// Play a MIDI note
await JuceAudioPlatform.instance.playNote(60, 0.8); // Middle C

// Stop the note
await JuceAudioPlatform.instance.stopNote(60);
```

### 5. Audio Visualization

```dart
// Real-time spectrum analyzer
StreamBuilder<List<double>>(
  stream: audioEngine.spectralDataStream,
  builder: (context, snapshot) {
    return SpectrumAnalyzer(
      frequencyData: snapshot.data ?? [],
    );
  },
),

// Level meters
StreamBuilder<double>(
  stream: audioEngine.inputLevelStream,
  builder: (context, snapshot) {
    return LevelMeter(
      level: snapshot.data ?? 0.0,
      isInput: true,
    );
  },
),
```

### 6. Virtual Keyboard

```dart
KeyboardWidget(
  numberOfKeys: 24,
  onNotePressed: (midiNote, velocity) async {
    await JuceAudioPlatform.instance.playNote(midiNote, velocity);
  },
  onNoteReleased: (midiNote) async {
    await JuceAudioPlatform.instance.stopNote(midiNote);
  },
)
```

## Advanced Usage

### Custom Audio Processing

```dart
// Listen to real-time audio levels
audioEngine.outputLevelStream.listen((level) {
  final db = DecibelConverter.gainToDecibels(level);
  print('Output level: ${DecibelConverter.decibelString(db)}');
});

// Analyze frequencies
final audioData = [/* your audio samples */];
final frequencies = FrequencyAnalyzer.analyzeFrequencies(audioData);
final peakFreq = FrequencyAnalyzer.findPeakFrequency(audioData, 44100.0);
```

### Audio File Operations

```dart
// Load an audio file
final success = await JuceAudioPlatform.instance.loadAudioFile('path/to/audio.wav');

// Save processed audio
await JuceAudioPlatform.instance.saveAudioFile('path/to/output.wav', 'wav');
```

### MIDI Handling

```dart
// Get available MIDI devices
final midiInputs = await JuceAudioPlatform.instance.getMidiInputDevices();
final midiOutputs = await JuceAudioPlatform.instance.getMidiOutputDevices();

// Open MIDI devices
await JuceAudioPlatform.instance.openMidiInput('MIDI Keyboard');
await JuceAudioPlatform.instance.openMidiOutput('MIDI Synthesizer');

// Send MIDI messages
await JuceAudioPlatform.instance.sendMidiMessage([0x90, 60, 127]); // Note On
```

## Audio Utilities

### Decibel Conversion

```dart
// Convert between linear and decibel scales
final gain = 0.5;
final db = DecibelConverter.gainToDecibels(gain);
final backToGain = DecibelConverter.decibelsToGain(db);

print(DecibelConverter.decibelString(db)); // "-6.0 dB"
```

### Audio Processing Utilities

```dart
// Normalize audio data
final normalizedAudio = AudioUtils.normalize(audioData);

// Apply fade in/out
final fadedAudio = AudioUtils.applyFade(
  audioData,
  fadeInDuration: 0.1,
  fadeOutDuration: 0.2,
);

// Mix two audio signals
final mixedAudio = AudioUtils.mixAudio(audio1, audio2, gain1: 0.7, gain2: 0.8);
```

### Frequency Analysis

```dart
// Convert frequency to musical note
final note = FrequencyAnalyzer.frequencyToNote(440.0); // "A4"

// MIDI conversions
final freq = Oscillator.midiToFrequency(69); // 440.0 Hz (A4)
final midi = Oscillator.frequencyToMidi(440.0); // 69
```

## Sample Rates and Quality

The plugin supports various sample rates for different quality requirements:

- **8 kHz** - Telephone quality
- **16 kHz** - Wideband audio
- **22.05 kHz** - Low quality music
- **44.1 kHz** - CD quality (default)
- **48 kHz** - Professional audio
- **88.2 kHz** - High definition
- **96 kHz** - Ultra HD
- **192 kHz** - Studio master

```dart
// Get sample rate information
final description = AudioSampleRate.getDescription(44100.0);
final quality = AudioSampleRate.getQualityDescription(44100.0);
```

## Effect Presets

### Reverb Presets

```dart
// Use built-in reverb presets
final smallRoom = await Reverb.create(Reverb.smallRoom);
final cathedral = await Reverb.create(Reverb.cathedral);
final ambient = await Reverb.create(Reverb.ambient);
```

### Delay Presets

```dart
// Use delay presets
final shortEcho = await Delay.create(DelayParameters.shortEcho);
final longDelay = await Delay.create(DelayParameters.longDelay);
```

### Distortion Presets

```dart
// Use distortion presets
final clean = await Distortion.create(DistortionParameters.clean);
final crunch = await Distortion.create(DistortionParameters.crunch);
final heavy = await Distortion.create(DistortionParameters.heavy);
```

## Performance Considerations

### Buffer Size and Latency

- **Smaller buffer sizes** (64-256 samples) = lower latency, higher CPU usage
- **Larger buffer sizes** (1024-2048 samples) = higher latency, lower CPU usage
- **Recommended**: 512 samples for balanced performance

```dart
// Calculate latency
final deviceManager = AudioDeviceManager.instance;
final latencyMs = deviceManager.approximateLatencyMs;
final isRealtimeSuitable = deviceManager.isRealtimeSuitable;
```

## Error Handling

```dart
try {
  await audioEngine.initialize();
  await audioEngine.startAudioProcessing();
} catch (e) {
  print('Audio engine error: $e');
  // Handle error appropriately
}
```

## Architecture

The plugin follows a layered architecture:

1. **Flutter Dart API** - High-level Flutter widgets and utilities
2. **Platform Interface** - Method channel communication layer
3. **Platform Implementation** - Kotlin (Android) and Swift/Objective-C++ (iOS)
4. **Native JUCE Engine** - C++ audio processing core

## Requirements

- **Flutter** 3.3.0 or higher
- **Dart** 3.8.1 or higher
- **Android** API level 21 (Android 5.0) or higher
- **iOS** 11.0 or higher
- **JUCE** 7.0+ (bundled with plugin)

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

- 📖 [Documentation](https://pub.dev/documentation/juce_audio/latest/)
- 🐛 [Issue Tracker](https://github.com/your-username/juce_audio/issues)
- 💬 [Discussions](https://github.com/your-username/juce_audio/discussions)

## Acknowledgments

- [JUCE Framework](https://juce.com/) - The powerful C++ audio development framework
- [Flutter](https://flutter.dev/) - Google's UI toolkit for beautiful, natively compiled applications
- The JUCE and Flutter communities for their invaluable contributions

