/// ADSR envelope generator
class Envelope {
  final double attack;
  final double decay;
  final double sustain;
  final double release;

  const Envelope({
    this.attack = 0.1,
    this.decay = 0.1,
    this.sustain = 0.7,
    this.release = 0.3,
  });
}
