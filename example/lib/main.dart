import 'package:flutter/material.dart';
import 'package:juce_audio/juce_audio.dart';
import 'package:juce_audio/juce_audio_platform_interface.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize JUCE audio engine
  try {
    await JuceAudio.initialize();
    debugPrint('JUCE Audio initialized successfully');
  } catch (e) {
    debugPrint('Failed to initialize JUCE Audio: $e');
  }

  runApp(const JuceAudioDemo());
}

class JuceAudioDemo extends StatelessWidget {
  const JuceAudioDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JUCE Audio Demo',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final JuceAudioEngine _audioEngine = JuceAudioEngine.instance;
  bool _isEngineInitialized = false;
  bool _isProcessing = false;
  String _platformVersion = 'Unknown';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    try {
      // Get platform version
      final platformVersion = await JuceAudio().getPlatformVersion();

      // Check if already initialized
      final isInitialized = _audioEngine.isInitialized;

      setState(() {
        _platformVersion = platformVersion ?? 'Unknown';
        _isEngineInitialized = isInitialized;
      });

      if (!isInitialized) {
        await _audioEngine.initialize();
        setState(() {
          _isEngineInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize audio: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JUCE Audio Demo'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.settings), text: 'Engine'),
            Tab(icon: Icon(Icons.music_note), text: 'Synthesis'),
            Tab(icon: Icon(Icons.tune), text: 'Effects'),
            Tab(icon: Icon(Icons.piano), text: 'MIDI'),
            Tab(icon: Icon(Icons.show_chart), text: 'Visualization'),
            Tab(icon: Icon(Icons.folder_open), text: 'Files'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEngineTab(),
          _buildSynthesisTab(),
          _buildEffectsTab(),
          _buildMidiTab(),
          _buildVisualizationTab(),
          _buildFilesTab(),
        ],
      ),
    );
  }

  Widget _buildEngineTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Platform: $_platformVersion'),
                  const SizedBox(height: 8),
                  Text(
                    'Engine Status: ${_isEngineInitialized ? "Initialized" : "Not Initialized"}',
                  ),
                  const SizedBox(height: 8),
                  Text('Processing: ${_isProcessing ? "Active" : "Stopped"}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isEngineInitialized ? _toggleProcessing : null,
                  child: Text(
                    _isProcessing ? 'Stop Processing' : 'Start Processing',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Audio Levels',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildAudioLevelMeters(),
        ],
      ),
    );
  }

  Widget _buildAudioLevelMeters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('Input: '),
                Expanded(
                  child: StreamBuilder<double>(
                    stream: _audioEngine.inputLevelStream,
                    builder: (context, snapshot) {
                      final level = snapshot.data ?? 0.0;
                      return LinearProgressIndicator(
                        value: level,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          level > 0.8
                              ? Colors.red
                              : level > 0.6
                              ? Colors.orange
                              : Colors.green,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                StreamBuilder<double>(
                  stream: _audioEngine.inputLevelStream,
                  builder: (context, snapshot) {
                    final level = snapshot.data ?? 0.0;
                    final db = DecibelConverter.gainToDecibels(level);
                    return Text(DecibelConverter.decibelString(db));
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Output: '),
                Expanded(
                  child: StreamBuilder<double>(
                    stream: _audioEngine.outputLevelStream,
                    builder: (context, snapshot) {
                      final level = snapshot.data ?? 0.0;
                      return LinearProgressIndicator(
                        value: level,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          level > 0.8
                              ? Colors.red
                              : level > 0.6
                              ? Colors.orange
                              : Colors.green,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                StreamBuilder<double>(
                  stream: _audioEngine.outputLevelStream,
                  builder: (context, snapshot) {
                    final level = snapshot.data ?? 0.0;
                    final db = DecibelConverter.gainToDecibels(level);
                    return Text(DecibelConverter.decibelString(db));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSynthesisTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Oscillator Type',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    children: OscillatorType.values.map((type) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ElevatedButton(
                          onPressed: () => _setOscillatorType(type),
                          child: Text(type.name.toUpperCase()),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Note Testing',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    children: [
                      _buildNoteButton('C4', 60),
                      _buildNoteButton('D4', 62),
                      _buildNoteButton('E4', 64),
                      _buildNoteButton('F4', 65),
                      _buildNoteButton('G4', 67),
                      _buildNoteButton('A4', 69),
                      _buildNoteButton('B4', 71),
                      _buildNoteButton('C5', 72),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(child: KeyboardWidget(numberOfKeys: 24)),
        ],
      ),
    );
  }

  Widget _buildNoteButton(String noteName, int midiNote) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTapDown: (_) => _playNote(midiNote, 0.8),
        onTapUp: (_) => _stopNote(midiNote),
        onTapCancel: () => _stopNote(midiNote),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue),
          ),
          child: Text(noteName),
        ),
      ),
    );
  }

  Widget _buildEffectsTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildEffectCard('Reverb', [
              _buildEffectButton(
                'Small Room',
                () => _addReverb(Reverb.smallRoom),
              ),
              _buildEffectButton(
                'Large Hall',
                () => _addReverb(Reverb.largeHall),
              ),
              _buildEffectButton(
                'Cathedral',
                () => _addReverb(Reverb.cathedral),
              ),
              _buildEffectButton('Ambient', () => _addReverb(Reverb.ambient)),
            ]),
            _buildEffectCard('Delay', [
              _buildEffectButton(
                'Short Echo',
                () => _addDelay(DelayParameters.shortEcho),
              ),
              _buildEffectButton(
                'Medium Delay',
                () => _addDelay(DelayParameters.mediumDelay),
              ),
              _buildEffectButton(
                'Long Delay',
                () => _addDelay(DelayParameters.longDelay),
              ),
            ]),
            _buildEffectCard('Distortion', [
              _buildEffectButton(
                'Clean',
                () => _addDistortion(DistortionParameters.clean),
              ),
              _buildEffectButton(
                'Crunch',
                () => _addDistortion(DistortionParameters.crunch),
              ),
              _buildEffectButton(
                'Heavy',
                () => _addDistortion(DistortionParameters.heavy),
              ),
              _buildEffectButton(
                'Fuzz',
                () => _addDistortion(DistortionParameters.fuzz),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildEffectCard(String title, List<Widget> buttons) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(children: buttons),
          ],
        ),
      ),
    );
  }

  Widget _buildEffectButton(String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
      child: ElevatedButton(onPressed: onPressed, child: Text(label)),
    );
  }

  Widget _buildMidiTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MIDI Devices',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _refreshMidiDevices,
                    child: const Text('Refresh MIDI Devices'),
                  ),
                  const SizedBox(height: 8),
                  const Text('MIDI devices will be listed here when available'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizationTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spectrum Analyzer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: StreamBuilder<List<double>>(
                        stream: _audioEngine.spectralDataStream,
                        builder: (context, snapshot) {
                          return SpectrumAnalyzer(
                            frequencyData: snapshot.data ?? [],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilesTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Audio File Operations',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _loadAudioFile,
                          child: const Text('Load Audio File'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveAudioFile,
                          child: const Text('Save Audio File'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleProcessing() async {
    try {
      if (_isProcessing) {
        await _audioEngine.stopAudioProcessing();
      } else {
        await _audioEngine.startAudioProcessing();
      }
      setState(() {
        _isProcessing = !_isProcessing;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle processing: $e')),
        );
      }
    }
  }

  Future<void> _setOscillatorType(OscillatorType type) async {
    try {
      await JuceAudioPlatform.instance.setOscillatorType(type.name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Oscillator type set to ${type.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to set oscillator type: $e')),
        );
      }
    }
  }

  Future<void> _playNote(int midiNote, double velocity) async {
    try {
      await JuceAudioPlatform.instance.playNote(midiNote, velocity);
    } catch (e) {
      debugPrint('Failed to play note: $e');
    }
  }

  Future<void> _stopNote(int midiNote) async {
    try {
      await JuceAudioPlatform.instance.stopNote(midiNote);
    } catch (e) {
      debugPrint('Failed to stop note: $e');
    }
  }

  Future<void> _addReverb(ReverbParameters parameters) async {
    try {
      await Reverb.create(parameters);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Reverb effect added')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add reverb: $e')));
      }
    }
  }

  Future<void> _addDelay(DelayParameters parameters) async {
    try {
      await Delay.create(parameters);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Delay effect added')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add delay: $e')));
      }
    }
  }

  Future<void> _addDistortion(DistortionParameters parameters) async {
    try {
      await Distortion.create(parameters);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Distortion effect added')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add distortion: $e')));
      }
    }
  }

  Future<void> _refreshMidiDevices() async {
    try {
      final inputs = await JuceAudioPlatform.instance.getMidiInputDevices();
      final outputs = await JuceAudioPlatform.instance.getMidiOutputDevices();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Found ${inputs.length} inputs, ${outputs.length} outputs',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh MIDI devices: $e')),
        );
      }
    }
  }

  Future<void> _loadAudioFile() async {
    // In a real app, you would use file_picker or similar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File picker integration needed')),
    );
  }

  Future<void> _saveAudioFile() async {
    // In a real app, you would use file_picker or similar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File picker integration needed')),
    );
  }
}
