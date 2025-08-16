import 'dart:async';
import '../../juce_audio_platform_interface.dart';

/// Main JUCE audio engine that manages audio processing and device management
class JuceAudioEngine {
  static JuceAudioEngine? _instance;
  static JuceAudioEngine get instance => _instance ??= JuceAudioEngine._();

  JuceAudioEngine._();

  bool _isInitialized = false;
  bool _isProcessing = false;

  StreamController<double>? _inputLevelController;
  StreamController<double>? _outputLevelController;
  StreamController<List<double>>? _spectralDataController;

  Timer? _levelMeterTimer;
  Timer? _spectralDataTimer;

  /// Initialize the JUCE audio engine
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    final result = await JuceAudioPlatform.instance.initialize();
    if (result) {
      _isInitialized = true;
      _startAudioMonitoring();
    }
    return result;
  }

  /// Shutdown the audio engine
  Future<void> shutdown() async {
    if (!_isInitialized) return;

    await stopAudioProcessing();
    await JuceAudioPlatform.instance.shutdown();

    _stopAudioMonitoring();
    _isInitialized = false;
  }

  /// Check if the engine is initialized
  bool get isInitialized => _isInitialized;

  /// Check if audio processing is active
  bool get isProcessing => _isProcessing;

  /// Start audio processing
  Future<void> startAudioProcessing() async {
    if (!_isInitialized) {
      throw StateError('Audio engine not initialized');
    }

    await JuceAudioPlatform.instance.startAudioProcessing();
    _isProcessing = true;
  }

  /// Stop audio processing
  Future<void> stopAudioProcessing() async {
    if (!_isInitialized) return;

    await JuceAudioPlatform.instance.stopAudioProcessing();
    _isProcessing = false;
  }

  /// Get available audio devices
  Future<List<String>> getAudioDevices() async {
    if (!_isInitialized) {
      throw StateError('Audio engine not initialized');
    }
    return JuceAudioPlatform.instance.getAudioDevices();
  }

  /// Set the active audio device
  Future<bool> setAudioDevice(String deviceName) async {
    if (!_isInitialized) {
      throw StateError('Audio engine not initialized');
    }
    return JuceAudioPlatform.instance.setAudioDevice(deviceName);
  }

  /// Set the sample rate
  Future<void> setSampleRate(double sampleRate) async {
    if (!_isInitialized) {
      throw StateError('Audio engine not initialized');
    }
    await JuceAudioPlatform.instance.setSampleRate(sampleRate);
  }

  /// Set the buffer size
  Future<void> setBufferSize(int bufferSize) async {
    if (!_isInitialized) {
      throw StateError('Audio engine not initialized');
    }
    await JuceAudioPlatform.instance.setBufferSize(bufferSize);
  }

  /// Stream of input audio levels (0.0 to 1.0)
  Stream<double> get inputLevelStream {
    _inputLevelController ??= StreamController<double>.broadcast();
    return _inputLevelController!.stream;
  }

  /// Stream of output audio levels (0.0 to 1.0)
  Stream<double> get outputLevelStream {
    _outputLevelController ??= StreamController<double>.broadcast();
    return _outputLevelController!.stream;
  }

  /// Stream of spectral analysis data (frequency domain)
  Stream<List<double>> get spectralDataStream {
    _spectralDataController ??= StreamController<List<double>>.broadcast();
    return _spectralDataController!.stream;
  }

  void _startAudioMonitoring() {
    // Update audio levels at 30 FPS
    _levelMeterTimer = Timer.periodic(
      const Duration(milliseconds: 33),
      (_) => _updateAudioLevels(),
    );

    // Update spectral data at 15 FPS
    _spectralDataTimer = Timer.periodic(
      const Duration(milliseconds: 66),
      (_) => _updateSpectralData(),
    );
  }

  void _stopAudioMonitoring() {
    _levelMeterTimer?.cancel();
    _spectralDataTimer?.cancel();
    _levelMeterTimer = null;
    _spectralDataTimer = null;

    _inputLevelController?.close();
    _outputLevelController?.close();
    _spectralDataController?.close();
    _inputLevelController = null;
    _outputLevelController = null;
    _spectralDataController = null;
  }

  Future<void> _updateAudioLevels() async {
    if (!_isInitialized || _inputLevelController == null) return;

    try {
      final inputLevel = await JuceAudioPlatform.instance.getInputLevel();
      final outputLevel = await JuceAudioPlatform.instance.getOutputLevel();

      _inputLevelController?.add(inputLevel);
      _outputLevelController?.add(outputLevel);
    } catch (e) {
      // Silently handle errors during monitoring
    }
  }

  Future<void> _updateSpectralData() async {
    if (!_isInitialized || _spectralDataController == null) return;

    try {
      final spectralData = await JuceAudioPlatform.instance.getSpectralData();
      _spectralDataController?.add(spectralData);
    } catch (e) {
      // Silently handle errors during monitoring
    }
  }

  /// Dispose of the engine and clean up resources
  void dispose() {
    _stopAudioMonitoring();
  }
}
