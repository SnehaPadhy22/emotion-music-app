import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class AuthDatabase {
  static final AuthDatabase _instance = AuthDatabase._internal();
  factory AuthDatabase() => _instance;
  AuthDatabase._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, "authuser.db");

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // ✅ Create users table only
        await db.execute('''
          CREATE TABLE IF NOT EXISTS users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');

        // ✅ Insert default user only if table is empty
        final check = await db.query("users");
        if (check.isEmpty) {
          await db.insert("users", {
            "name": "Sneha",
            "email": "sneha@gmail.com",
            "password": "123456",
          });
        }
      },
    );
  }

  Future<int> registerUser(String name, String email, String password) async {
    final db = await database;
    return db.insert("users", {
      "name": name,
      "email": email.toLowerCase(),
      "password": password,
    });
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final result = await db.query(
      "users",
      where: "LOWER(email) = ? AND password = ?",
      whereArgs: [email.toLowerCase(), password],
      limit: 1,
    );

    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return db.query("users", orderBy: "id DESC");
  }

  // ---------------------------------------------------------
  // ✅ Get user by email (for settings/change password)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query(
      "users",
      where: "LOWER(email) = ?",
      whereArgs: [email.toLowerCase()],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  // ---------------------------------------------------------
  // ✅ Update password by email
  // ---------------------------------------------------------
  Future<bool> updatePasswordByEmail(String email, String newPassword) async {
    final db = await database;
    int updated = await db.update(
      "users",
      {"password": newPassword},
      where: "LOWER(email) = ?",
      whereArgs: [email.toLowerCase()],
    );
    return updated > 0;
  }

  // ---------------------------------------------------------
  // ✅ Delete user (future use)
  // ---------------------------------------------------------
  Future<int> deleteUserByEmail(String email) async {
    final db = await database;
    return db.delete(
      "users",
      where: "LOWER(email) = ?",
      whereArgs: [email.toLowerCase()],
    );
  }

  // ---------------------------------------------------------
  // ✅ Close DB when needed
  // ---------------------------------------------------------
  Future<void> close() async {
    final db = await database;
    await db.close();
    _db = null;
  }
}
