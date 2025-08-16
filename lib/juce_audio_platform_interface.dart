import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'juce_audio_method_channel.dart';

abstract class JuceAudioPlatform extends PlatformInterface {
  /// Constructs a JuceAudioPlatform.
  JuceAudioPlatform() : super(token: _token);

  static final Object _token = Object();

  static JuceAudioPlatform _instance = MethodChannelJuceAudio();

  /// The default instance of [JuceAudioPlatform] to use.
  ///
  /// Defaults to [MethodChannelJuceAudio].
  static JuceAudioPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [JuceAudioPlatform] when
  /// they register themselves.
  static set instance(JuceAudioPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  // Core Engine Methods
  Future<bool> initialize() {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  Future<void> shutdown() {
    throw UnimplementedError('shutdown() has not been implemented.');
  }

  Future<bool> isInitialized() {
    throw UnimplementedError('isInitialized() has not been implemented.');
  }

  // Audio Device Management
  Future<List<String>> getAudioDevices() {
    throw UnimplementedError('getAudioDevices() has not been implemented.');
  }

  Future<bool> setAudioDevice(String deviceName) {
    throw UnimplementedError('setAudioDevice() has not been implemented.');
  }

  Future<void> setSampleRate(double sampleRate) {
    throw UnimplementedError('setSampleRate() has not been implemented.');
  }

  Future<void> setBufferSize(int bufferSize) {
    throw UnimplementedError('setBufferSize() has not been implemented.');
  }

  // Audio Processing
  Future<void> startAudioProcessing() {
    throw UnimplementedError(
      'startAudioProcessing() has not been implemented.',
    );
  }

  Future<void> stopAudioProcessing() {
    throw UnimplementedError('stopAudioProcessing() has not been implemented.');
  }

  // MIDI Methods
  Future<List<String>> getMidiInputDevices() {
    throw UnimplementedError('getMidiInputDevices() has not been implemented.');
  }

  Future<List<String>> getMidiOutputDevices() {
    throw UnimplementedError(
      'getMidiOutputDevices() has not been implemented.',
    );
  }

  Future<bool> openMidiInput(String deviceName) {
    throw UnimplementedError('openMidiInput() has not been implemented.');
  }

  Future<bool> openMidiOutput(String deviceName) {
    throw UnimplementedError('openMidiOutput() has not been implemented.');
  }

  Future<void> sendMidiMessage(List<int> message) {
    throw UnimplementedError('sendMidiMessage() has not been implemented.');
  }

  // Audio File I/O
  Future<bool> loadAudioFile(String filePath) {
    throw UnimplementedError('loadAudioFile() has not been implemented.');
  }

  Future<bool> saveAudioFile(String filePath, String format) {
    throw UnimplementedError('saveAudioFile() has not been implemented.');
  }

  // Effects Processing
  Future<void> addReverbEffect(Map<String, dynamic> parameters) {
    throw UnimplementedError('addReverbEffect() has not been implemented.');
  }

  Future<void> addDelayEffect(Map<String, dynamic> parameters) {
    throw UnimplementedError('addDelayEffect() has not been implemented.');
  }

  Future<void> addDistortionEffect(Map<String, dynamic> parameters) {
    throw UnimplementedError('addDistortionEffect() has not been implemented.');
  }

  Future<void> removeEffect(String effectId) {
    throw UnimplementedError('removeEffect() has not been implemented.');
  }

  // Synthesis
  Future<void> playNote(int midiNote, double velocity) {
    throw UnimplementedError('playNote() has not been implemented.');
  }

  Future<void> stopNote(int midiNote) {
    throw UnimplementedError('stopNote() has not been implemented.');
  }

  Future<void> setOscillatorType(String type) {
    throw UnimplementedError('setOscillatorType() has not been implemented.');
  }

  // Audio Analysis
  Future<List<double>> getSpectralData() {
    throw UnimplementedError('getSpectralData() has not been implemented.');
  }

  Future<double> getInputLevel() {
    throw UnimplementedError('getInputLevel() has not been implemented.');
  }

  Future<double> getOutputLevel() {
    throw UnimplementedError('getOutputLevel() has not been implemented.');
  }
}
