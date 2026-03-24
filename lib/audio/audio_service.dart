import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;

  AudioService._internal() {
    _attachIndexListener();
  }

  final AudioPlayer player = AudioPlayer();

  // 🔥 THIS IS THE FIX
  final ValueNotifier<int> currentIndexNotifier = ValueNotifier(-1);

  List<Map<String, dynamic>> currentPlaylist = [];

  String? get currentTitle =>
      currentIndexNotifier.value >= 0 &&
              currentIndexNotifier.value < currentPlaylist.length
          ? currentPlaylist[currentIndexNotifier.value]['title']
          : null;

  String? get currentArtist =>
      currentIndexNotifier.value >= 0 &&
              currentIndexNotifier.value < currentPlaylist.length
          ? currentPlaylist[currentIndexNotifier.value]['artist']
          : null;

  String? get currentUrl =>
      currentIndexNotifier.value >= 0 &&
              currentIndexNotifier.value < currentPlaylist.length
          ? currentPlaylist[currentIndexNotifier.value]['url']
          : null;

  /// USER TAP
  Future<void> initPlaylist(
    List<Map<String, dynamic>> playlist,
    int index,
  ) async {
    currentPlaylist = playlist;

    final sources = playlist.map((song) {
      final path = song['url'].toString();

      if (path.startsWith('http')) {
        return AudioSource.uri(Uri.parse(path));
      }
      if (path.startsWith('/') || path.contains('storage')) {
        return AudioSource.uri(Uri.file(path));
      }

      final file = path.replaceFirst('assets/songs/', '');
      return AudioSource.asset('assets/songs/$file');
    }).toList();

    await player.stop();
    await player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: index,
    );

    // 🔥 NOTIFY UI
    currentIndexNotifier.value = index;

    await player.play();
  }

  void _attachIndexListener() {
    player.currentIndexStream.listen((i) {
      if (i == null) return;
      currentIndexNotifier.value = i; // 🔥 NOTIFY UI
    });
  }

  Future<void> play() => player.play();
  Future<void> pause() => player.pause();

  Future<void> next() async {
    if (player.hasNext) {
      await player.seekToNext();
    }
  }

  Future<void> previous() async {
    if (player.hasPrevious) {
      await player.seekToPrevious();
    }
  }

  bool get hasSong => currentIndexNotifier.value != -1;
}
