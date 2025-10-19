import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db.dart';
import 'models.dart';

class AuthService {
  static const _keyLoggedInUsername = 'logged_in_username';

  final AppDatabase _db = AppDatabase();

  String _hash(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  Future<bool> signUp(String username, String password) async {
    final existing = await _db.findUserByUsername(username);
    if (existing != null) return false;
    final user = UserAccount(username: username, passwordHash: _hash(password));
    await _db.insertUser(user);
    return true;
  }

  Future<bool> signIn(String username, String password) async {
    final user = await _db.findUserByUsername(username);
    if (user == null) return false;
    if (user.passwordHash != _hash(password)) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLoggedInUsername, username);
    return true;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedInUsername);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyLoggedInUsername);
  }

  Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_keyLoggedInUsername);
    if (username == null) return null;
    final user = await _db.findUserByUsername(username);
    return user?.id;
  }
}
