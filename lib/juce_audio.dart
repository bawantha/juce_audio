/// Comprehensive Flutter plugin for JUCE audio framework
///
/// Provides cross-platform audio processing, synthesis, effects, MIDI support,
/// and audio visualization capabilities powered by the JUCE C++ framework.
library;

// Core audio functionality
export 'src/core/juce_audio_engine.dart';
export 'src/core/audio_device_manager.dart';
export 'src/core/audio_buffer.dart';
export 'src/core/audio_sample_rate.dart';

// Audio processing and effects
export 'src/effects/reverb.dart';
export 'src/effects/delay.dart';
export 'src/effects/distortion.dart';
export 'src/effects/chorus.dart';
export 'src/effects/compressor.dart';
export 'src/effects/equalizer.dart';
export 'src/effects/filter.dart';

// Audio synthesis
export 'src/synthesis/oscillator.dart';
export 'src/synthesis/synthesizer.dart';
export 'src/synthesis/sampler.dart';
export 'src/synthesis/envelope.dart';

// MIDI support
export 'src/midi/midi_device.dart';
export 'src/midi/midi_message.dart';
export 'src/midi/midi_input.dart';
export 'src/midi/midi_output.dart';

// Audio I/O
export 'src/io/audio_file_reader.dart';
export 'src/io/audio_file_writer.dart';
export 'src/io/audio_format.dart';

// Visualization
export 'src/visualization/audio_visualizer.dart';
export 'src/visualization/spectrum_analyzer.dart';
export 'src/visualization/waveform_display.dart';
export 'src/visualization/level_meter.dart';

// Widgets
export 'src/widgets/audio_player_widget.dart';
export 'src/widgets/audio_recorder_widget.dart';
export 'src/widgets/audio_mixer_widget.dart';
export 'src/widgets/keyboard_widget.dart';

// Utilities
export 'src/utils/audio_utils.dart';
export 'src/utils/decibel_converter.dart';
export 'src/utils/frequency_analyzer.dart';

// Platform interface
import 'juce_audio_platform_interface.dart';

/// Main JUCE Audio plugin class providing access to the audio engine
class JuceAudio {
  /// Get the platform version
  Future<String?> getPlatformVersion() {
    return JuceAudioPlatform.instance.getPlatformVersion();
  }

  /// Initialize the JUCE audio engine
  static Future<bool> initialize() async {
    return JuceAudioPlatform.instance.initialize();
  }

  /// Shutdown the JUCE audio engine
  static Future<void> shutdown() async {
    return JuceAudioPlatform.instance.shutdown();
  }

  /// Check if the audio engine is initialized
  static Future<bool> isInitialized() async {
    return JuceAudioPlatform.instance.isInitialized();
  }
}
