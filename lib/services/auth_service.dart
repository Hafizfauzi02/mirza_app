import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Local, on-device auth: accounts are stored (with hashed passwords) in
/// shared preferences. Replace with a real backend when available.
class AuthService {
  static const _usersKey = 'auth_users';
  static const _sessionKey = 'auth_session';

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('$email:$password')).toString();

  Map<String, dynamic> _users(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  Future<void> signUp(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw AuthException('An account with this email already exists.');
    }
    users[key] = {'name': name.trim(), 'hash': _hash(key, password)};
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<void> logIn(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    final user = users[key] as Map<String, dynamic>?;
    if (user == null) {
      throw AuthException('No account found. Please sign up first.');
    }
    if (user['hash'] != _hash(key, password)) {
      throw AuthException('Incorrect password.');
    }
    await prefs.setString(_sessionKey, key);
  }

  Future<void> logOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
