import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'juce_audio_platform_interface.dart';

/// An implementation of [JuceAudioPlatform] that uses method channels.
class MethodChannelJuceAudio extends JuceAudioPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('juce_audio');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  // Core Engine Methods
  @override
  Future<bool> initialize() async {
    final result = await methodChannel.invokeMethod<bool>('initialize');
    return result ?? false;
  }

  @override
  Future<void> shutdown() async {
    await methodChannel.invokeMethod<void>('shutdown');
  }

  @override
  Future<bool> isInitialized() async {
    final result = await methodChannel.invokeMethod<bool>('isInitialized');
    return result ?? false;
  }

  // Audio Device Management
  @override
  Future<List<String>> getAudioDevices() async {
    final result = await methodChannel.invokeMethod<List>('getAudioDevices');
    return result?.cast<String>() ?? [];
  }

  @override
  Future<bool> setAudioDevice(String deviceName) async {
    final result = await methodChannel.invokeMethod<bool>('setAudioDevice', {
      'deviceName': deviceName,
    });
    return result ?? false;
  }

  @override
  Future<void> setSampleRate(double sampleRate) async {
    await methodChannel.invokeMethod<void>('setSampleRate', {
      'sampleRate': sampleRate,
    });
  }

  @override
  Future<void> setBufferSize(int bufferSize) async {
    await methodChannel.invokeMethod<void>('setBufferSize', {
      'bufferSize': bufferSize,
    });
  }

  // Audio Processing
  @override
  Future<void> startAudioProcessing() async {
    await methodChannel.invokeMethod<void>('startAudioProcessing');
  }

  @override
  Future<void> stopAudioProcessing() async {
    await methodChannel.invokeMethod<void>('stopAudioProcessing');
  }

  // MIDI Methods
  @override
  Future<List<String>> getMidiInputDevices() async {
    final result = await methodChannel.invokeMethod<List>(
      'getMidiInputDevices',
    );
    return result?.cast<String>() ?? [];
  }

  @override
  Future<List<String>> getMidiOutputDevices() async {
    final result = await methodChannel.invokeMethod<List>(
      'getMidiOutputDevices',
    );
    return result?.cast<String>() ?? [];
  }

  @override
  Future<bool> openMidiInput(String deviceName) async {
    final result = await methodChannel.invokeMethod<bool>('openMidiInput', {
      'deviceName': deviceName,
    });
    return result ?? false;
  }

  @override
  Future<bool> openMidiOutput(String deviceName) async {
    final result = await methodChannel.invokeMethod<bool>('openMidiOutput', {
      'deviceName': deviceName,
    });
    return result ?? false;
  }

  @override
  Future<void> sendMidiMessage(List<int> message) async {
    await methodChannel.invokeMethod<void>('sendMidiMessage', {
      'message': message,
    });
  }

  // Audio File I/O
  @override
  Future<bool> loadAudioFile(String filePath) async {
    final result = await methodChannel.invokeMethod<bool>('loadAudioFile', {
      'filePath': filePath,
    });
    return result ?? false;
  }

  @override
  Future<bool> saveAudioFile(String filePath, String format) async {
    final result = await methodChannel.invokeMethod<bool>('saveAudioFile', {
      'filePath': filePath,
      'format': format,
    });
    return result ?? false;
  }

  // Effects Processing
  @override
  Future<void> addReverbEffect(Map<String, dynamic> parameters) async {
    await methodChannel.invokeMethod<void>('addReverbEffect', parameters);
  }

  @override
  Future<void> addDelayEffect(Map<String, dynamic> parameters) async {
    await methodChannel.invokeMethod<void>('addDelayEffect', parameters);
  }

  @override
  Future<void> addDistortionEffect(Map<String, dynamic> parameters) async {
    await methodChannel.invokeMethod<void>('addDistortionEffect', parameters);
  }

  @override
  Future<void> removeEffect(String effectId) async {
    await methodChannel.invokeMethod<void>('removeEffect', {
      'effectId': effectId,
    });
  }

  // Synthesis
  @override
  Future<void> playNote(int midiNote, double velocity) async {
    await methodChannel.invokeMethod<void>('playNote', {
      'midiNote': midiNote,
      'velocity': velocity,
    });
  }

  @override
  Future<void> stopNote(int midiNote) async {
    await methodChannel.invokeMethod<void>('stopNote', {'midiNote': midiNote});
  }

  @override
  Future<void> setOscillatorType(String type) async {
    await methodChannel.invokeMethod<void>('setOscillatorType', {'type': type});
  }

  // Audio Analysis
  @override
  Future<List<double>> getSpectralData() async {
    final result = await methodChannel.invokeMethod<List>('getSpectralData');
    return result?.cast<double>() ?? [];
  }

  @override
  Future<double> getInputLevel() async {
    final result = await methodChannel.invokeMethod<double>('getInputLevel');
    return result ?? 0.0;
  }

  @override
  Future<double> getOutputLevel() async {
    final result = await methodChannel.invokeMethod<double>('getOutputLevel');
    return result ?? 0.0;
  }
}
