/// Compressor effect parameters
class CompressorParameters {
  final double threshold;
  final double ratio;
  final double attack;
  final double release;
  final double makeupGain;

  const CompressorParameters({
    this.threshold = 0.5,
    this.ratio = 4.0,
    this.attack = 10.0,
    this.release = 100.0,
    this.makeupGain = 0.0,
  });
}

/// Compressor effect processor
class Compressor {
  final String effectId;
  final CompressorParameters parameters;

  const Compressor(this.effectId, this.parameters);
}
