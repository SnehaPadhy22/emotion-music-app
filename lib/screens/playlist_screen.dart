import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../audio/audio_service.dart';
import 'add_song_screen.dart';
import 'music_player_screen.dart';

class PlaylistScreen extends StatefulWidget {
  final String? emotion;
  final bool isFavorite;

  const PlaylistScreen({
    super.key,
    this.emotion,
    this.isFavorite = false,
  });

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  List<Map<String, dynamic>> songs = [];
  List<Map<String, dynamic>> filteredSongs = [];
  bool isLoading = true;

  final AudioService _audioService = AudioService();

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  // --------------------------------------------
  // LOAD SONGS
  // --------------------------------------------
  Future<void> _loadSongs() async {
    setState(() => isLoading = true);

    final db = await DatabaseHelper().database;
    List<Map<String, dynamic>> data;

    if (widget.isFavorite) {
      data = await db.query(
        'songs',
        where: 'isFav = ?',
        whereArgs: [1],
        orderBy: 'title ASC',
      );
    } else if (widget.emotion != null) {
      data = await db.query(
        'songs',
        where: 'LOWER(emotion) = ?',
        whereArgs: [widget.emotion!.toLowerCase()],
        orderBy: 'title ASC',
      );
    } else {
      data = await db.query(
        'songs',
        orderBy: 'title ASC',
      );
    }

    setState(() {
      songs = data;
      filteredSongs = data;
      isLoading = false;
    });
  }

  // --------------------------------------------
  // SEARCH
  // --------------------------------------------
  void _search(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredSongs = songs.where((song) {
        return song['title'].toLowerCase().contains(q) ||
            song['artist'].toLowerCase().contains(q);
      }).toList();
    });
  }

  // --------------------------------------------
  // DELETE SONG
  // --------------------------------------------
  Future<void> _deleteSong(int id) async {
    await DatabaseHelper().deleteSong(id);
    _loadSongs();
  }

  // --------------------------------------------
  // FAVORITE
  // --------------------------------------------
  Widget _favoriteIcon(Map<String, dynamic> song) {
    final isFav = (song['isFav'] ?? 0) == 1;

    return IconButton(
      icon: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? Colors.red : Theme.of(context).iconTheme.color,
      ),
      onPressed: () async {
        await DatabaseHelper().toggleFavorite(
          song['id'],
          isFav ? 0 : 1,
        );
        _loadSongs();
      },
    );
  }

  // --------------------------------------------
  // EMOTION BUTTONS
  // --------------------------------------------
  Widget _emotionButtons() {
    final emotions = ['happy', 'sad', 'calm', 'neutral'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: emotions.map((e) {
        return ElevatedButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PlaylistScreen(emotion: e),
              ),
            );
          },
          child: Text(e.toUpperCase()),
        );
      }).toList(),
    );
  }

  // --------------------------------------------
  // UI
  // --------------------------------------------
  @override
  Widget build(BuildContext context) {
    final subtitleColor =
        Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.isFavorite
              ? "Favourite Songs ❤️"
              : widget.emotion != null
                  ? "Mood: ${widget.emotion!.toUpperCase()}"
                  : "Your Playlist",
        ),
      ),
      body: Column(
        children: [
          if (!widget.isFavorite && widget.emotion == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: _emotionButtons(),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: "Search songs...",
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),

          // 🎵 SONG LIST
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredSongs.isEmpty
                    ? const Center(child: Text("No songs found"))
                    : ListView.builder(
                        itemCount: filteredSongs.length,
                        itemBuilder: (context, index) {
                          final s = filteredSongs[index];

                          return ListTile(
                            leading: const Icon(
                              Icons.music_note,
                              color: Colors.purple,
                            ),
                            title: Text(s['title']),
                            subtitle: Text(
                              s['artist'],
                              style: TextStyle(color: subtitleColor),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _favoriteIcon(s),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () =>
                                      _deleteSong(s['id']),
                                ),
                              ],
                            ),

                            // ✅ SINGLE TAP = PLAY SONG ONLY
                            onTap: () async {
                              await _audioService.initPlaylist(
                                filteredSongs,
                                index,
                              );
                            },
                          );
                        },
                      ),
          ),

          // 🎵 MINI PLAYER (SYNCED, NO DELAY)
          ValueListenableBuilder<int>(
            valueListenable: _audioService.currentIndexNotifier,
            builder: (context, index, _) {
              if (index == -1) return const SizedBox();

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MusicPlayerScreen(
                        playlist: _audioService.currentPlaylist,
                        initialIndex: index,
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 70,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 6,
                        offset: Offset(0, -2),
                        color: Colors.black12,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.music_note_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              _audioService.currentTitle ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _audioService.currentArtist ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyle(color: subtitleColor),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _audioService.player.playing
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                        onPressed: () {
                          _audioService.player.playing
                              ? _audioService.pause()
                              : _audioService.play();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor:
            Theme.of(context).colorScheme.primary,
        child: Icon(
          Icons.add,
          color:
              Theme.of(context).colorScheme.onPrimary,
        ),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddSongScreen(),
            ),
          );
          if (res == true) _loadSongs();
        },
      ),
    );
  }
}
