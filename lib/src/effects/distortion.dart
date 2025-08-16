import '../../juce_audio_platform_interface.dart';

/// Parameters for configuring distortion effect
class DistortionParameters {
  /// Drive amount (0.0 to 1.0) - controls the amount of distortion
  final double drive;

  /// Tone control (-1.0 to 1.0) - negative for darker, positive for brighter
  final double tone;

  /// Output level (0.0 to 1.0) - final output gain
  final double outputLevel;

  /// Distortion type
  final DistortionType type;

  const DistortionParameters({
    this.drive = 0.5,
    this.tone = 0.0,
    this.outputLevel = 0.7,
    this.type = DistortionType.overdrive,
  });

  factory DistortionParameters.fromMap(Map<String, dynamic> map) {
    return DistortionParameters(
      drive: (map['drive'] as num?)?.toDouble() ?? 0.5,
      tone: (map['tone'] as num?)?.toDouble() ?? 0.0,
      outputLevel: (map['outputLevel'] as num?)?.toDouble() ?? 0.7,
      type: DistortionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => DistortionType.overdrive,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'drive': drive,
      'tone': tone,
      'outputLevel': outputLevel,
      'type': type.name,
    };
  }

  DistortionParameters copyWith({
    double? drive,
    double? tone,
    double? outputLevel,
    DistortionType? type,
  }) {
    return DistortionParameters(
      drive: drive ?? this.drive,
      tone: tone ?? this.tone,
      outputLevel: outputLevel ?? this.outputLevel,
      type: type ?? this.type,
    );
  }

  // Preset distortion configurations
  static const DistortionParameters clean = DistortionParameters(
    drive: 0.1,
    tone: 0.0,
    outputLevel: 0.8,
    type: DistortionType.overdrive,
  );

  static const DistortionParameters crunch = DistortionParameters(
    drive: 0.4,
    tone: 0.2,
    outputLevel: 0.7,
    type: DistortionType.overdrive,
  );

  static const DistortionParameters heavy = DistortionParameters(
    drive: 0.8,
    tone: 0.1,
    outputLevel: 0.6,
    type: DistortionType.distortion,
  );

  static const DistortionParameters fuzz = DistortionParameters(
    drive: 0.9,
    tone: -0.1,
    outputLevel: 0.5,
    type: DistortionType.fuzz,
  );
}

/// Types of distortion effects
enum DistortionType { overdrive, distortion, fuzz, bitCrush }

/// Distortion effect processor
class Distortion {
  final String _effectId;
  DistortionParameters _parameters;

  Distortion._(this._effectId, this._parameters);

  static Future<Distortion> create([DistortionParameters? parameters]) async {
    final params = parameters ?? const DistortionParameters();
    final effectId = 'distortion_${DateTime.now().millisecondsSinceEpoch}';

    await JuceAudioPlatform.instance.addDistortionEffect({
      'effectId': effectId,
      ...params.toMap(),
    });

    return Distortion._(effectId, params);
  }

  DistortionParameters get parameters => _parameters;

  Future<void> updateParameters(DistortionParameters newParameters) async {
    await JuceAudioPlatform.instance.addDistortionEffect({
      'effectId': _effectId,
      ...newParameters.toMap(),
    });
    _parameters = newParameters;
  }

  Future<void> setDrive(double drive) async {
    final newParams = _parameters.copyWith(drive: drive);
    await updateParameters(newParams);
  }

  Future<void> setTone(double tone) async {
    final newParams = _parameters.copyWith(tone: tone);
    await updateParameters(newParams);
  }

  Future<void> setOutputLevel(double outputLevel) async {
    final newParams = _parameters.copyWith(outputLevel: outputLevel);
    await updateParameters(newParams);
  }

  Future<void> setType(DistortionType type) async {
    final newParams = _parameters.copyWith(type: type);
    await updateParameters(newParams);
  }

  Future<void> dispose() async {
    await JuceAudioPlatform.instance.removeEffect(_effectId);
  }

  String get effectId => _effectId;
}
