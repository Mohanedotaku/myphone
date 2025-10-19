import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'myphone.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL
          );
        ''');
        await db.execute('''
          CREATE TABLE contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT,
            FOREIGN KEY (user_id) REFERENCES users (id)
          );
        ''');
      },
    );
  }

  // Contacts CRUD
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return db.insert('contacts', contact.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateContact(Contact contact) async {
    final db = await database;
    return db.update('contacts', contact.toMap(),
        where: 'id = ?', whereArgs: [contact.id]);
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Contact>> getAllContacts(int userId, {String? query}) async {
    final db = await database;
    List<Map<String, Object?>> rows;
    if (query != null && query.trim().isNotEmpty) {
      final like = '%${query.trim()}%';
      rows = await db.query(
        'contacts',
        where: 'user_id = ? AND (name LIKE ? OR phone LIKE ? OR email LIKE ?)',
        whereArgs: [userId, like, like, like],
        orderBy: 'name COLLATE NOCASE',
      );
    } else {
      rows = await db.query(
        'contacts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'name COLLATE NOCASE',
      );
    }
    return rows.map(Contact.fromMap).toList();
  }

  // Users
  Future<UserAccount?> findUserByUsername(String username) async {
    final db = await database;
    final rows = await db.query('users',
        where: 'username = ?', whereArgs: [username], limit: 1);
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<int> insertUser(UserAccount user) async {
    final db = await database;
    return db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }
}
