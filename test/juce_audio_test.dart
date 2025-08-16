import 'package:flutter_test/flutter_test.dart';
import 'package:juce_audio/juce_audio.dart';
import 'package:juce_audio/juce_audio_platform_interface.dart';
import 'package:juce_audio/juce_audio_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockJuceAudioPlatform
    with MockPlatformInterfaceMixin
    implements JuceAudioPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<bool> initialize() => Future.value(true);

  @override
  Future<void> shutdown() => Future.value();

  @override
  Future<bool> isInitialized() => Future.value(true);

  @override
  Future<List<String>> getAudioDevices() => Future.value(['Mock Device']);

  @override
  Future<bool> setAudioDevice(String deviceName) => Future.value(true);

  @override
  Future<void> setSampleRate(double sampleRate) => Future.value();

  @override
  Future<void> setBufferSize(int bufferSize) => Future.value();

  @override
  Future<void> startAudioProcessing() => Future.value();

  @override
  Future<void> stopAudioProcessing() => Future.value();

  @override
  Future<List<String>> getMidiInputDevices() =>
      Future.value(['Mock MIDI Input']);

  @override
  Future<List<String>> getMidiOutputDevices() =>
      Future.value(['Mock MIDI Output']);

  @override
  Future<bool> openMidiInput(String deviceName) => Future.value(true);

  @override
  Future<bool> openMidiOutput(String deviceName) => Future.value(true);

  @override
  Future<void> sendMidiMessage(List<int> message) => Future.value();

  @override
  Future<bool> loadAudioFile(String filePath) => Future.value(true);

  @override
  Future<bool> saveAudioFile(String filePath, String format) =>
      Future.value(true);

  @override
  Future<void> addReverbEffect(Map<String, dynamic> parameters) =>
      Future.value();

  @override
  Future<void> addDelayEffect(Map<String, dynamic> parameters) =>
      Future.value();

  @override
  Future<void> addDistortionEffect(Map<String, dynamic> parameters) =>
      Future.value();

  @override
  Future<void> removeEffect(String effectId) => Future.value();

  @override
  Future<void> playNote(int midiNote, double velocity) => Future.value();

  @override
  Future<void> stopNote(int midiNote) => Future.value();

  @override
  Future<void> setOscillatorType(String type) => Future.value();

  @override
  Future<List<double>> getSpectralData() => Future.value([0.1, 0.2, 0.3]);

  @override
  Future<double> getInputLevel() => Future.value(0.5);

  @override
  Future<double> getOutputLevel() => Future.value(0.7);
}

void main() {
  final JuceAudioPlatform initialPlatform = JuceAudioPlatform.instance;

  test('$MethodChannelJuceAudio is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelJuceAudio>());
  });

  test('getPlatformVersion', () async {
    JuceAudio juceAudioPlugin = JuceAudio();
    MockJuceAudioPlatform fakePlatform = MockJuceAudioPlatform();
    JuceAudioPlatform.instance = fakePlatform;

    expect(await juceAudioPlugin.getPlatformVersion(), '42');
  });
}
