import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../audio/audio_service.dart';

class MusicPlayerScreen extends StatefulWidget {
  final List<Map<String, dynamic>> playlist;
  final int initialIndex;

  const MusicPlayerScreen({
    Key? key,
    required this.playlist,
    required this.initialIndex,
  }) : super(key: key);

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final AudioService _audioService = AudioService();
  late AudioPlayer _player;

  StreamSubscription<int?>? _indexSub;
  late int _currentIndex;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _player = _audioService.player;

    // ✅ FIX: Always trust passed index
    _currentIndex = widget.initialIndex;

    _attachListener();
  }

  void _attachListener() {
    _indexSub?.cancel();

    _indexSub = _player.currentIndexStream.listen((i) {
      if (!mounted || i == null) return;
      setState(() => _currentIndex = i);
    });

    setState(() => _isLoading = false);
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes)}:${two(d.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _indexSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final song = widget.playlist[_currentIndex];
    final title = song['title'];
    final artist = song['artist'];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.music_note_rounded,
              size: 110, color: Colors.purple),
          const SizedBox(height: 18),

          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(artist),

          const SizedBox(height: 38),

          StreamBuilder<Duration>(
            stream: _player.positionStream,
            builder: (_, snapshot) {
              final pos = snapshot.data ?? Duration.zero;
              final dur = _player.duration ?? Duration.zero;

              return Column(
                children: [
                  Slider(
                    value: pos.inSeconds
                        .clamp(0, dur.inSeconds)
                        .toDouble(),
                    max: dur.inSeconds > 0
                        ? dur.inSeconds.toDouble()
                        : 1,
                    onChanged: (v) =>
                        _player.seek(Duration(seconds: v.toInt())),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_format(pos)),
                        Text(_format(dur)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous, size: 40),
                        onPressed: () async {
                          if (_player.hasPrevious) {
                            await _player.seekToPrevious();
                          }
                        },
                      ),

                      IconButton(
                        icon: Icon(
                          _player.playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          size: 65,
                        ),
                        onPressed: () {
                          _player.playing
                              ? _player.pause()
                              : _player.play();
                          setState(() {});
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.skip_next, size: 40),
                        onPressed: () async {
                          if (_player.hasNext) {
                            await _player.seekToNext();
                          }
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
