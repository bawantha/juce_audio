import 'package:flutter/widgets.dart';

/// Audio visualizer widget
class AudioVisualizer extends StatelessWidget {
  final List<double> audioData;
  final double width;
  final double height;

  const AudioVisualizer({
    super.key,
    required this.audioData,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width, height: height, child: const Placeholder());
  }
}
