/// MIDI message types
enum MidiMessageType { noteOn, noteOff, controlChange, programChange }

/// MIDI message
class MidiMessage {
  final MidiMessageType type;
  final int channel;
  final List<int> data;

  const MidiMessage({
    required this.type,
    required this.channel,
    required this.data,
  });
}
