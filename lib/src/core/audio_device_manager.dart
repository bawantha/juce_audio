import '../../juce_audio_platform_interface.dart';

/// Audio device information
class AudioDeviceInfo {
  final String name;
  final String id;
  final bool isInput;
  final bool isOutput;
  final List<double> supportedSampleRates;
  final List<int> supportedBufferSizes;

  const AudioDeviceInfo({
    required this.name,
    required this.id,
    required this.isInput,
    required this.isOutput,
    required this.supportedSampleRates,
    required this.supportedBufferSizes,
  });

  @override
  String toString() => 'AudioDeviceInfo(name: $name, id: $id)';
}

/// Manages audio device discovery, selection, and configuration
class AudioDeviceManager {
  static AudioDeviceManager? _instance;
  static AudioDeviceManager get instance =>
      _instance ??= AudioDeviceManager._();

  AudioDeviceManager._();

  String? _currentDeviceName;
  double _currentSampleRate = 44100.0;
  int _currentBufferSize = 512;

  /// Get all available audio devices
  Future<List<String>> getAvailableDevices() async {
    return JuceAudioPlatform.instance.getAudioDevices();
  }

  /// Set the active audio device
  Future<bool> setDevice(String deviceName) async {
    final success = await JuceAudioPlatform.instance.setAudioDevice(deviceName);
    if (success) {
      _currentDeviceName = deviceName;
    }
    return success;
  }

  /// Get the currently selected device
  String? get currentDevice => _currentDeviceName;

  /// Set the sample rate
  Future<void> setSampleRate(double sampleRate) async {
    await JuceAudioPlatform.instance.setSampleRate(sampleRate);
    _currentSampleRate = sampleRate;
  }

  /// Get the current sample rate
  double get currentSampleRate => _currentSampleRate;

  /// Set the buffer size
  Future<void> setBufferSize(int bufferSize) async {
    await JuceAudioPlatform.instance.setBufferSize(bufferSize);
    _currentBufferSize = bufferSize;
  }

  /// Get the current buffer size
  int get currentBufferSize => _currentBufferSize;

  /// Get recommended sample rates
  List<double> get recommendedSampleRates => [
    8000.0, // Telephone quality
    16000.0, // Wideband audio
    22050.0, // Low quality music
    44100.0, // CD quality
    48000.0, // Professional audio
    88200.0, // High definition
    96000.0, // Ultra high definition
    192000.0, // Studio master
  ];

  /// Get recommended buffer sizes
  List<int> get recommendedBufferSizes => [
    64, // Very low latency (high CPU)
    128, // Low latency
    256, // Balanced
    512, // Standard
    1024, // Higher latency (lower CPU)
    2048, // Very high latency
  ];

  /// Calculate approximate latency in milliseconds
  double get approximateLatencyMs {
    return (_currentBufferSize / _currentSampleRate) * 1000.0;
  }

  /// Check if current configuration is suitable for real-time audio
  bool get isRealtimeSuitable {
    return approximateLatencyMs <= 20.0; // Under 20ms is generally acceptable
  }
}
