import '../../juce_audio_platform_interface.dart';

/// Parameters for configuring reverb effect
class ReverbParameters {
  /// Room size (0.0 to 1.0)
  final double roomSize;

  /// Damping factor (0.0 to 1.0)
  final double damping;

  /// Wet signal level (0.0 to 1.0)
  final double wetLevel;

  /// Dry signal level (0.0 to 1.0)
  final double dryLevel;

  /// Reverb width (0.0 to 1.0)
  final double width;

  /// Freeze mode (infinite reverb)
  final bool freezeMode;

  const ReverbParameters({
    this.roomSize = 0.5,
    this.damping = 0.5,
    this.wetLevel = 0.3,
    this.dryLevel = 0.4,
    this.width = 1.0,
    this.freezeMode = false,
  });

  /// Create reverb parameters from a map
  factory ReverbParameters.fromMap(Map<String, dynamic> map) {
    return ReverbParameters(
      roomSize: (map['roomSize'] as num?)?.toDouble() ?? 0.5,
      damping: (map['damping'] as num?)?.toDouble() ?? 0.5,
      wetLevel: (map['wetLevel'] as num?)?.toDouble() ?? 0.3,
      dryLevel: (map['dryLevel'] as num?)?.toDouble() ?? 0.4,
      width: (map['width'] as num?)?.toDouble() ?? 1.0,
      freezeMode: map['freezeMode'] as bool? ?? false,
    );
  }

  /// Convert to map for platform communication
  Map<String, dynamic> toMap() {
    return {
      'roomSize': roomSize,
      'damping': damping,
      'wetLevel': wetLevel,
      'dryLevel': dryLevel,
      'width': width,
      'freezeMode': freezeMode,
    };
  }

  /// Create a copy with modified parameters
  ReverbParameters copyWith({
    double? roomSize,
    double? damping,
    double? wetLevel,
    double? dryLevel,
    double? width,
    bool? freezeMode,
  }) {
    return ReverbParameters(
      roomSize: roomSize ?? this.roomSize,
      damping: damping ?? this.damping,
      wetLevel: wetLevel ?? this.wetLevel,
      dryLevel: dryLevel ?? this.dryLevel,
      width: width ?? this.width,
      freezeMode: freezeMode ?? this.freezeMode,
    );
  }

  @override
  String toString() {
    return 'ReverbParameters(roomSize: $roomSize, damping: $damping, '
        'wetLevel: $wetLevel, dryLevel: $dryLevel, width: $width, '
        'freezeMode: $freezeMode)';
  }
}

/// Reverb effect processor based on JUCE's reverb implementation
class Reverb {
  final String _effectId;
  ReverbParameters _parameters;

  Reverb._(this._effectId, this._parameters);

  /// Create a new reverb effect with the given parameters
  static Future<Reverb> create([ReverbParameters? parameters]) async {
    final params = parameters ?? const ReverbParameters();
    final effectId = 'reverb_${DateTime.now().millisecondsSinceEpoch}';

    await JuceAudioPlatform.instance.addReverbEffect({
      'effectId': effectId,
      ...params.toMap(),
    });

    return Reverb._(effectId, params);
  }

  /// Get the current reverb parameters
  ReverbParameters get parameters => _parameters;

  /// Update reverb parameters
  Future<void> updateParameters(ReverbParameters newParameters) async {
    await JuceAudioPlatform.instance.addReverbEffect({
      'effectId': _effectId,
      ...newParameters.toMap(),
    });
    _parameters = newParameters;
  }

  /// Set room size (0.0 to 1.0)
  Future<void> setRoomSize(double roomSize) async {
    final newParams = _parameters.copyWith(roomSize: roomSize);
    await updateParameters(newParams);
  }

  /// Set damping factor (0.0 to 1.0)
  Future<void> setDamping(double damping) async {
    final newParams = _parameters.copyWith(damping: damping);
    await updateParameters(newParams);
  }

  /// Set wet signal level (0.0 to 1.0)
  Future<void> setWetLevel(double wetLevel) async {
    final newParams = _parameters.copyWith(wetLevel: wetLevel);
    await updateParameters(newParams);
  }

  /// Set dry signal level (0.0 to 1.0)
  Future<void> setDryLevel(double dryLevel) async {
    final newParams = _parameters.copyWith(dryLevel: dryLevel);
    await updateParameters(newParams);
  }

  /// Set reverb width (0.0 to 1.0)
  Future<void> setWidth(double width) async {
    final newParams = _parameters.copyWith(width: width);
    await updateParameters(newParams);
  }

  /// Enable or disable freeze mode
  Future<void> setFreezeMode(bool freeze) async {
    final newParams = _parameters.copyWith(freezeMode: freeze);
    await updateParameters(newParams);
  }

  /// Remove this reverb effect from the audio processing chain
  Future<void> dispose() async {
    await JuceAudioPlatform.instance.removeEffect(_effectId);
  }

  /// Get the unique effect ID
  String get effectId => _effectId;

  /// Preset configurations for common reverb types
  static const ReverbParameters smallRoom = ReverbParameters(
    roomSize: 0.3,
    damping: 0.6,
    wetLevel: 0.2,
    dryLevel: 0.8,
    width: 0.8,
  );

  static const ReverbParameters mediumRoom = ReverbParameters(
    roomSize: 0.5,
    damping: 0.5,
    wetLevel: 0.3,
    dryLevel: 0.7,
    width: 1.0,
  );

  static const ReverbParameters largeHall = ReverbParameters(
    roomSize: 0.8,
    damping: 0.3,
    wetLevel: 0.4,
    dryLevel: 0.6,
    width: 1.0,
  );

  static const ReverbParameters cathedral = ReverbParameters(
    roomSize: 1.0,
    damping: 0.2,
    wetLevel: 0.5,
    dryLevel: 0.5,
    width: 1.0,
  );

  static const ReverbParameters ambient = ReverbParameters(
    roomSize: 0.7,
    damping: 0.4,
    wetLevel: 0.6,
    dryLevel: 0.4,
    width: 1.0,
  );
}
