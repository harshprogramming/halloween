import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MusicController.I.init();
  await SfxController.I.init();
  runApp(const TwoPageApp());
}

class MusicController {
  MusicController._();
  static final MusicController I = MusicController._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> init() async {
    try {
      await _player.setAsset('assets/Ghost_House.mp3');
      await _player.setLoopMode(LoopMode.one);
    } catch (e) {
      debugPrint('Audio init error: $e');
    }
  }

  Stream<bool> get playingStream => _player.playingStream;
  bool get isPlaying => _player.playing;

  Future<void> toggle() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> stop() => _player.stop();
  Future<void> dispose() async => _player.dispose();
}

class SfxController {
  SfxController._();
  static final SfxController I = SfxController._();

  final AudioPlayer _blackTap = AudioPlayer();
  final AudioPlayer _orangeTap = AudioPlayer();

  Future<void> init() async {
    try {
      await _blackTap.setAsset('assets/boo.mp3');
      await _orangeTap.setAsset('assets/mama-luigi-scream.mp3');
      await _blackTap.setVolume(1.0);
      await _orangeTap.setVolume(1.0);
    } catch (e) {
      debugPrint('SFX init error: $e');
    }
  }

  Future<void> playBlack() async {
    try {
      await _blackTap.seek(Duration.zero);
      await _blackTap.play();
    } catch (e) {
      debugPrint('SFX black error: $e');
    }
  }

  Future<void> playOrange() async {
    try {
      await _orangeTap.seek(Duration.zero);
      await _orangeTap.play();
    } catch (e) {
      debugPrint('SFX orange error: $e');
    }
  }

  Future<void> dispose() async {
    await _blackTap.dispose();
    await _orangeTap.dispose();
  }
}

class TwoPageApp extends StatelessWidget {
  const TwoPageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Two Page App + Music',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const BlackPage(),
    );
  }
}

class BlackPage extends StatefulWidget {
  const BlackPage({super.key});

  @override
  State<BlackPage> createState() => _BlackPageState();
}

class _BlackPageState extends State<BlackPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('BOOOOOOO!!!!', style: TextStyle(color: Colors.white)),
        leading: StreamBuilder<bool>(
          stream: MusicController.I.playingStream,
          initialData: MusicController.I.isPlaying,
          builder: (context, snapshot) {
            final isPlaying = snapshot.data ?? false;
            return IconButton(
              tooltip: isPlaying ? 'Pause music' : 'Play music',
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                color: Colors.orange,
              ),
              onPressed: MusicController.I.toggle,
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.orange),
            tooltip: 'Go to Orange Page',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrangePage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: GestureDetector(
          onTap: SfxController.I.playBlack,
          child: Semantics(
            button: true,
            label: 'Play black page sound',
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final glow = 30 + (_controller.value * 30);
                return Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.8),
                        blurRadius: glow,
                        spreadRadius: glow / 2,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/boo_mario.webp',
                    width: 220,
                    fit: BoxFit.contain,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class OrangePage extends StatelessWidget {
  const OrangePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text('AAAAAHHHHHH!!?!?!?!', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          tooltip: 'Back to Black Page',
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          StreamBuilder<bool>(
            stream: MusicController.I.playingStream,
            initialData: MusicController.I.isPlaying,
            builder: (context, snapshot) {
              final isPlaying = snapshot.data ?? false;
              return IconButton(
                tooltip: isPlaying ? 'Pause music' : 'Play music',
                icon: Icon(
                  isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: Colors.black,
                ),
                onPressed: MusicController.I.toggle,
              );
            },
          ),
        ],
      ),
      body: Center(
        child: GestureDetector(
          onTap: SfxController.I.playOrange,
          child: Semantics(
            button: true,
            label: 'Play orange page sound',
            child: Image.asset(
              'assets/Scared_Luigi.webp',
              width: 220,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
