import 'dart:typed_data';
import 'dart:math' as math;

/// Represents an audio buffer containing samples for multiple channels
class AudioBuffer {
  final List<Float32List> _channels;
  final int _numSamples;
  final double _sampleRate;

  /// Create an audio buffer with the specified number of channels and samples
  AudioBuffer(int numChannels, int numSamples, this._sampleRate)
    : _channels = List.generate(numChannels, (_) => Float32List(numSamples)),
      _numSamples = numSamples;

  /// Create an audio buffer from existing channel data
  AudioBuffer.fromChannels(this._channels, this._sampleRate)
    : _numSamples = _channels.isNotEmpty ? _channels[0].length : 0;

  /// Number of audio channels
  int get numChannels => _channels.length;

  /// Number of samples per channel
  int get numSamples => _numSamples;

  /// Sample rate in Hz
  double get sampleRate => _sampleRate;

  /// Duration in seconds
  double get duration => _numSamples / _sampleRate;

  /// Get sample data for a specific channel
  Float32List getChannelData(int channel) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }
    return _channels[channel];
  }

  /// Set sample data for a specific channel
  void setChannelData(int channel, Float32List data) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }
    if (data.length != _numSamples) {
      throw ArgumentError(
        'Data length ${data.length} does not match buffer size $_numSamples',
      );
    }
    _channels[channel].setAll(0, data);
  }

  /// Get a single sample from a specific channel
  double getSample(int channel, int sample) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }
    if (sample < 0 || sample >= _numSamples) {
      throw ArgumentError('Sample index $sample out of range');
    }
    return _channels[channel][sample];
  }

  /// Set a single sample in a specific channel
  void setSample(int channel, int sample, double value) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }
    if (sample < 0 || sample >= _numSamples) {
      throw ArgumentError('Sample index $sample out of range');
    }
    _channels[channel][sample] = value;
  }

  /// Clear all audio data (set to zero)
  void clear() {
    for (final channel in _channels) {
      channel.fillRange(0, channel.length, 0.0);
    }
  }

  /// Apply gain to all channels
  void applyGain(double gain) {
    for (final channel in _channels) {
      for (int i = 0; i < channel.length; i++) {
        channel[i] *= gain;
      }
    }
  }

  /// Mix another buffer into this buffer
  void addFrom(AudioBuffer other, [double gain = 1.0]) {
    final channelsToMix = numChannels < other.numChannels
        ? numChannels
        : other.numChannels;
    final samplesToMix = numSamples < other.numSamples
        ? numSamples
        : other.numSamples;

    for (int ch = 0; ch < channelsToMix; ch++) {
      final thisChannel = _channels[ch];
      final otherChannel = other._channels[ch];

      for (int i = 0; i < samplesToMix; i++) {
        thisChannel[i] += otherChannel[i] * gain;
      }
    }
  }

  /// Copy data from another buffer
  void copyFrom(AudioBuffer other) {
    final channelsToCopy = numChannels < other.numChannels
        ? numChannels
        : other.numChannels;
    final samplesToCopy = numSamples < other.numSamples
        ? numSamples
        : other.numSamples;

    for (int ch = 0; ch < channelsToCopy; ch++) {
      _channels[ch].setRange(0, samplesToCopy, other._channels[ch]);
    }
  }

  /// Get RMS (Root Mean Square) level for a channel
  double getRMSLevel(int channel) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }

    final channelData = _channels[channel];
    double sum = 0.0;

    for (final sample in channelData) {
      sum += sample * sample;
    }

    return math.sqrt((sum / channelData.length).abs());
  }

  /// Get peak level for a channel
  double getPeakLevel(int channel) {
    if (channel < 0 || channel >= _channels.length) {
      throw ArgumentError('Channel index $channel out of range');
    }

    final channelData = _channels[channel];
    double peak = 0.0;

    for (final sample in channelData) {
      final abs = sample.abs();
      if (abs > peak) {
        peak = abs;
      }
    }

    return peak;
  }

  /// Convert to mono by averaging all channels
  AudioBuffer toMono() {
    if (numChannels == 1) {
      return AudioBuffer.fromChannels([
        Float32List.fromList(_channels[0]),
      ], _sampleRate);
    }

    final monoData = Float32List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      double sum = 0.0;
      for (int ch = 0; ch < numChannels; ch++) {
        sum += _channels[ch][i];
      }
      monoData[i] = sum / numChannels;
    }

    return AudioBuffer.fromChannels([monoData], _sampleRate);
  }

  /// Create a stereo buffer from mono by duplicating the channel
  AudioBuffer toStereo() {
    if (numChannels >= 2) {
      return AudioBuffer.fromChannels([
        Float32List.fromList(_channels[0]),
        Float32List.fromList(_channels[1]),
      ], _sampleRate);
    }

    final channelData = Float32List.fromList(_channels[0]);
    return AudioBuffer.fromChannels([channelData, channelData], _sampleRate);
  }
}
