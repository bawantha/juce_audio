import '../../juce_audio_platform_interface.dart';

/// Parameters for configuring delay effect
class DelayParameters {
  /// Delay time in milliseconds
  final double delayTimeMs;

  /// Feedback amount (0.0 to 1.0)
  final double feedback;

  /// Wet signal level (0.0 to 1.0)
  final double wetLevel;

  /// Dry signal level (0.0 to 1.0)
  final double dryLevel;

  const DelayParameters({
    this.delayTimeMs = 250.0,
    this.feedback = 0.3,
    this.wetLevel = 0.3,
    this.dryLevel = 0.7,
  });

  factory DelayParameters.fromMap(Map<String, dynamic> map) {
    return DelayParameters(
      delayTimeMs: (map['delayTimeMs'] as num?)?.toDouble() ?? 250.0,
      feedback: (map['feedback'] as num?)?.toDouble() ?? 0.3,
      wetLevel: (map['wetLevel'] as num?)?.toDouble() ?? 0.3,
      dryLevel: (map['dryLevel'] as num?)?.toDouble() ?? 0.7,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'delayTimeMs': delayTimeMs,
      'feedback': feedback,
      'wetLevel': wetLevel,
      'dryLevel': dryLevel,
    };
  }

  DelayParameters copyWith({
    double? delayTimeMs,
    double? feedback,
    double? wetLevel,
    double? dryLevel,
  }) {
    return DelayParameters(
      delayTimeMs: delayTimeMs ?? this.delayTimeMs,
      feedback: feedback ?? this.feedback,
      wetLevel: wetLevel ?? this.wetLevel,
      dryLevel: dryLevel ?? this.dryLevel,
    );
  }

  // Preset delay configurations
  static const DelayParameters shortEcho = DelayParameters(
    delayTimeMs: 120.0,
    feedback: 0.2,
    wetLevel: 0.2,
    dryLevel: 0.8,
  );

  static const DelayParameters mediumDelay = DelayParameters(
    delayTimeMs: 375.0,
    feedback: 0.4,
    wetLevel: 0.3,
    dryLevel: 0.7,
  );

  static const DelayParameters longDelay = DelayParameters(
    delayTimeMs: 750.0,
    feedback: 0.5,
    wetLevel: 0.4,
    dryLevel: 0.6,
  );
}

/// Delay effect processor
class Delay {
  final String _effectId;
  DelayParameters _parameters;

  Delay._(this._effectId, this._parameters);

  static Future<Delay> create([DelayParameters? parameters]) async {
    final params = parameters ?? const DelayParameters();
    final effectId = 'delay_${DateTime.now().millisecondsSinceEpoch}';

    await JuceAudioPlatform.instance.addDelayEffect({
      'effectId': effectId,
      ...params.toMap(),
    });

    return Delay._(effectId, params);
  }

  DelayParameters get parameters => _parameters;

  Future<void> updateParameters(DelayParameters newParameters) async {
    await JuceAudioPlatform.instance.addDelayEffect({
      'effectId': _effectId,
      ...newParameters.toMap(),
    });
    _parameters = newParameters;
  }

  Future<void> setDelayTime(double delayTimeMs) async {
    final newParams = _parameters.copyWith(delayTimeMs: delayTimeMs);
    await updateParameters(newParams);
  }

  Future<void> setFeedback(double feedback) async {
    final newParams = _parameters.copyWith(feedback: feedback);
    await updateParameters(newParams);
  }

  Future<void> dispose() async {
    await JuceAudioPlatform.instance.removeEffect(_effectId);
  }

  String get effectId => _effectId;
}
