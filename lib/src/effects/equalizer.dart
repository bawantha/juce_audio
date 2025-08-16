/// Equalizer band configuration
class EQBand {
  final double frequency;
  final double gain;
  final double q;

  const EQBand({required this.frequency, this.gain = 0.0, this.q = 1.0});
}

/// Equalizer effect processor
class Equalizer {
  final String effectId;
  final List<EQBand> bands;

  const Equalizer(this.effectId, this.bands);
}
