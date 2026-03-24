// song_model.dart

class Song {
  final int songId;
  final String title;
  final String artist;
  final String genre;
  final String emotionTag;
  // Note: Add file_path/URL if you plan to store it here.

  Song({
    required this.songId,
    required this.title,
    required this.artist,
    required this.genre,
    required this.emotionTag,
  });

  // Factory method to create a Song object from a JSON map
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      songId: json['song_id'],
      title: json['title'],
      artist: json['artist'],
      genre: json['genre'],
      emotionTag: json['emotion_tag'],
    );
  }
}