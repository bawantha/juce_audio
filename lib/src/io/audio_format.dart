/// Audio file format types
enum AudioFormat { wav, mp3, flac, ogg, aiff }

/// Audio format configuration
class AudioFormatConfig {
  final AudioFormat format;
  final int sampleRate;
  final int channels;
  final int bitDepth;

  const AudioFormatConfig({
    required this.format,
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
  });
}
