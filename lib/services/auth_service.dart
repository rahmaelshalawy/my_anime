import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthOutcome { success, wrongCredentials, usernameTaken }

/// Accounts and the logged-in user.
///
/// WARNING: passwords are stored as plain text in shared_preferences.
/// That is ONLY for practice. Real apps check passwords on a server, store
/// hashes, and keep tokens in secure storage (we will do that later).
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _usersKey = 'auth_users';
  static const _currentUserKey = 'auth_current_user';

  String? _currentUser;

  String? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Call once in main() before the router starts.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = prefs.getString(_currentUserKey);
  }

  Future<AuthOutcome> signUp(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _readUsers(prefs);
    if (users.containsKey(username)) return AuthOutcome.usernameTaken;

    users[username] = password;
    await prefs.setString(_usersKey, jsonEncode(users));
    await _setCurrentUser(prefs, username);
    return AuthOutcome.success;
  }

  Future<AuthOutcome> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _readUsers(prefs);
    if (users[username] != password) return AuthOutcome.wrongCredentials;

    await _setCurrentUser(prefs, username);
    return AuthOutcome.success;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    _currentUser = null;
    notifyListeners(); // the router sends the user back to /login
  }

  Future<void> _setCurrentUser(SharedPreferences prefs, String username) async {
    await prefs.setString(_currentUserKey, username);
    _currentUser = username;
    notifyListeners(); // the router sends the user to /home
  }

  /// Many accounts can exist on one device: {"alice": "secret1", "bob": "pass22"}
  Map<String, String> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map((key, value) => MapEntry(key.toString(), value.toString()));
  }
}
