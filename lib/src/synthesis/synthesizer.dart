/// Basic synthesizer class
class Synthesizer {
  final String id;

  const Synthesizer(this.id);
}

/// Synthesizer voice
class SynthVoice {
  final int midiNote;
  final double velocity;

  const SynthVoice(this.midiNote, this.velocity);
}
