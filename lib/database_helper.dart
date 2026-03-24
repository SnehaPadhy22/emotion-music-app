import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  // ---------------------------------------------------------
  // GET DATABASE
  // ---------------------------------------------------------
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  // ---------------------------------------------------------
  // INITIALIZE DB
  // ---------------------------------------------------------
  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, "moodmusic.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertDefaultSongs(db);
      },
      onOpen: (db) async {
        // Required tables
        await db.execute("""
          CREATE TABLE IF NOT EXISTS users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT
          )
        """);

        await db.execute("""
          CREATE TABLE IF NOT EXISTS user_settings(
            id INTEGER PRIMARY KEY CHECK(id = 1),
            password TEXT
          )
        """);

        // Insert default settings row
        final settings = await db.query("user_settings");
        if (settings.isEmpty) {
          await db.insert("user_settings", {"id": 1, "password": null});
        }
      },
    );
  }

  // ---------------------------------------------------------
  // CREATE SONGS TABLE
  // ---------------------------------------------------------
  Future<void> _createTables(Database db) async {
    await db.execute("""
      CREATE TABLE IF NOT EXISTS songs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        artist TEXT,
        url TEXT NOT NULL,
        is_local INTEGER DEFAULT 1,
        emotion TEXT NOT NULL,
        isFav INTEGER NOT NULL DEFAULT 0
      )
    """);
  }

  // ---------------------------------------------------------
  // INSERT DEFAULT SONGS ONE TIME ONLY
  // ---------------------------------------------------------
  Future<void> _insertDefaultSongs(Database db) async {
    List<Map<String, dynamic>> songs = [

      // HAPPY
      {"title": "Badtameez Dil", "artist": "Benny Dayal", "url": "assets/songs/happy1.mp3", "emotion": "happy"},
      {"title": "Gallan Goodiyan", "artist": "Yashita Sharma", "url": "assets/songs/happy2.mp3", "emotion": "happy"},
      {"title": "Kar Gayi Chull", "artist": "Badshah", "url": "assets/songs/happy3.mp3", "emotion": "happy"},
      {"title": "Dil Ka Jo Haal", "artist": "Abhishek Bhattacharya", "url": "assets/songs/happy4.mp3", "emotion": "happy"},
      {"title": "Balam Pichkari", "artist": "Vishal Shekar", "url": "assets/songs/happy5.mp3", "emotion": "happy"},
      {"title": "Dil Chori", "artist": "Honey Singh", "url": "assets/songs/happy6.mp3", "emotion": "happy"},
      {"title": "Kala Chashma", "artist": "Amar Arshi", "url": "assets/songs/happy7.mp3", "emotion": "happy"},
      {"title": "Jugraafiya", "artist": "Udit Narayan & Shreya Ghoshal", "url": "assets/songs/happy8.mp3", "emotion": "happy"},

      // SAD
      {"title": "Agar Tum Saath Ho", "artist": "Alka & Arijit", "url": "assets/songs/sad1.mp3", "emotion": "sad"},
      {"title": "Phir Bhi Tumko Chaahunga", "artist": "Arijit Singh", "url": "assets/songs/sad2.mp3", "emotion": "sad"},
      {"title": "Tu Jaane Na", "artist": "Atif Aslam", "url": "assets/songs/sad3.mp3", "emotion": "sad"},
      {"title": "Tujhe Kitna Chahne Lage", "artist": "Arijit Singh", "url": "assets/songs/sad4.mp3", "emotion": "sad"},
      {"title": "Kabira Encore", "artist": "Arijit Singh", "url": "assets/songs/sad5.mp3", "emotion": "sad"},
      {"title": "Chale Aana", "artist": "Armaan Malik", "url": "assets/songs/sad6.mp3", "emotion": "sad"},
      {"title": "Meherma", "artist": "Darshan Raval", "url": "assets/songs/sad7.mp3", "emotion": "sad"},
      {"title": "Dooriyan", "artist": "Mohit Chauhan", "url": "assets/songs/sad8.mp3", "emotion": "sad"},
      {"title": "Barbaad", "artist": "Jubin Nautiyal", "url": "assets/songs/sad9.mp3", "emotion": "sad"},

      // CALM
      {"title": "Tu Hai Toh", "artist": "Bunny", "url": "assets/songs/calm1.mp3", "emotion": "calm"},
      {"title": "Raabta", "artist": "Arijit Singh", "url": "assets/songs/calm2.mp3", "emotion": "calm"},
      {"title": "Pehla Nasha", "artist": "Udit Narayan", "url": "assets/songs/calm3.mp3", "emotion": "calm"},
      {"title": "Rang Sharbaton Ka", "artist": "Atif Aslam", "url": "assets/songs/calm4.mp3", "emotion": "calm"},
      {"title": "Tera Ban Jaunga", "artist": "Akhil", "url": "assets/songs/calm5.mp3", "emotion": "calm"},
      {"title": "Tik Tik Vajate", "artist": "Sonu Nigam", "url": "assets/songs/calm6.mp3", "emotion": "calm"},
      {"title": "Kaise Hua", "artist": "Vishal Mishra", "url": "assets/songs/calm7.mp3", "emotion": "calm"},
      {"title": "Jaan Ban Gaye", "artist": "Mithoon", "url": "assets/songs/calm8.mp3", "emotion": "calm"},
      {"title": "Tum Se", "artist": "Sachin Jigar", "url": "assets/songs/calm9.mp3", "emotion": "calm"},
      {"title": "Kaise Ab Kahein", "artist": "Unknown", "url": "assets/songs/calm10.mp3", "emotion": "calm"},
      {"title": "Tum Ho Toh", "artist": "A R Rahman", "url": "assets/songs/calm11.mp3", "emotion": "calm"},
      {"title": "Darkhaast", "artist": "Arijit Singh", "url": "assets/songs/calm12.mp3", "emotion": "calm"},
      {"title": "Tera Rastaa Chhodoon Na", "artist": "Unknown", "url": "assets/songs/calm13.mp3", "emotion": "calm"},
      {"title": "Pehli Nazar Mein", "artist": "Atif Aslam", "url": "assets/songs/calm14.mp3", "emotion": "calm"},
      {"title": "I Love You", "artist": "Ash King", "url": "assets/songs/calm15.mp3", "emotion": "calm"},
      {"title": "Dooron Dooron", "artist": "Unknown", "url": "assets/songs/calm16.mp3", "emotion": "calm"},
      {"title": "Mala Ved Laagale", "artist": "Unknown", "url": "assets/songs/calm17.mp3", "emotion": "calm"},
      {"title": "Fakira", "artist": "Sanam Puri", "url": "assets/songs/calm18.mp3", "emotion": "calm"},
      {"title": "Be Intehaan", "artist": "Atif Aslam", "url": "assets/songs/calm19.mp3", "emotion": "calm"},
      {"title": "Ishq Bulaava", "artist": "Sanam Puri", "url": "assets/songs/calm20.mp3", "emotion": "calm"},
      {"title": "Sar Sukhachi Shravani", "artist": "Abhijeet Sawant", "url": "assets/songs/calm21.mp3", "emotion": "calm"},
      {"title": "Hrudayat Vaje Something", "artist": "Aarya Ambekar", "url": "assets/songs/calm22.mp3", "emotion": "calm"},
      {"title": "Gehra Hua", "artist": "Arijit Singh", "url": "assets/songs/calm23.mp3", "emotion": "calm"},
      {"title": "Tera Deedar Hua", "artist": "Javed Ali", "url": "assets/songs/calm24.mp3", "emotion": "calm"},
      {"title": "Ishq Murshid", "artist": "Unknown", "url": "assets/songs/calm25.mp3", "emotion": "calm"},
      {"title": "Girl I Need You", "artist": "Arijit Singh", "url": "assets/songs/calm26.mp3", "emotion": "calm"},
      {"title": "Tumhare Hi Rahenge Hum", "artist": "Sachin-Jigar", "url": "assets/songs/calm27.mp3", "emotion": "calm"},
      {"title": "Khat", "artist": "Navjot Ahuja", "url": "assets/songs/calm28.mp3", "emotion": "calm"},
      {"title": "Dhun", "artist": "Arijit Singh", "url": "assets/songs/calm29.mp3", "emotion": "calm"},
      {"title": "Zehnaseeb", "artist": "Chinmayi Sripaada & Shekhar Ravjiani", "url": "assets/songs/calm30.mp3", "emotion": "calm"},
      {"title": "Tere Hawale", "artist": "Arijit Singh", "url": "assets/songs/calm31.mp3", "emotion": "calm"},
      {"title": "Ishq Hai", "artist": "Anurag Saikia", "url": "assets/songs/calm32.mp3", "emotion": "calm"},

      // NEUTRAL
      {"title": "Ilahi", "artist": "Arijit Singh", "url": "assets/songs/neutral1.mp3", "emotion": "neutral"},
      {"title": "Kal Ho Na Ho", "artist": "Sonu Nigam", "url": "assets/songs/neutral2.mp3", "emotion": "neutral"},
      {"title": "Kuch Is Tarah", "artist": "Atif Aslam", "url": "assets/songs/neutral3.mp3", "emotion": "neutral"},
      {"title": "Tum Se Hi", "artist": "Mohit Chauhan", "url": "assets/songs/neutral4.mp3", "emotion": "neutral"},
      {"title": "Saibo", "artist": "Shreya Ghoshal", "url": "assets/songs/neutral5.mp3", "emotion": "neutral"},
    ];

    for (var s in songs) {
      await db.insert("songs", s);
    }
  }

  // ---------------------------------------------------------
  // PUBLIC METHODS USED IN UI
  // ---------------------------------------------------------
  Future<int> insertSong(Map<String, dynamic> song) async {
    final db = await database;
    return await db.insert("songs", song);
  }

  Future<int> deleteSong(int id) async {
    final db = await database;
    return await db.delete("songs", where: "id = ?", whereArgs: [id]);
  }

  Future<void> toggleFavorite(int id, int newValue) async {
    final db = await database;
    await db.update("songs", {"isFav": newValue}, where: "id = ?", whereArgs: [id]);
  }
}
