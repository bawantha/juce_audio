/// Chorus effect parameters
class ChorusParameters {
  final double rate;
  final double depth;
  final double feedback;
  final double wetLevel;
  final double dryLevel;

  const ChorusParameters({
    this.rate = 1.0,
    this.depth = 0.5,
    this.feedback = 0.3,
    this.wetLevel = 0.3,
    this.dryLevel = 0.7,
  });

  Map<String, dynamic> toMap() => {
    'rate': rate,
    'depth': depth,
    'feedback': feedback,
    'wetLevel': wetLevel,
    'dryLevel': dryLevel,
  };
}

/// Chorus effect processor
class Chorus {
  final String effectId;
  final ChorusParameters parameters;

  const Chorus(this.effectId, this.parameters);
}
