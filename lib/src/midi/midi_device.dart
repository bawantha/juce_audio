/// MIDI device information
class MidiDevice {
  final String name;
  final String id;
  final bool isInput;
  final bool isOutput;

  const MidiDevice({
    required this.name,
    required this.id,
    required this.isInput,
    required this.isOutput,
  });
}
