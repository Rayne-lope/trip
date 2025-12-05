import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:trip/main.dart';
import 'package:trip/models/user.dart';

class AuthService {
  /// Hash password using SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Register new user
  Future<bool> register(String username, String password) async {
    if (userBox.containsKey(username)) {
      throw Exception('Username sudah terdaftar.');
    }

    final hashedPassword = _hashPassword(password);
    final newUser = User(
      username: username,
      passwordHash: hashedPassword,
    );

    await userBox.put(username, newUser);
    return true;
  }

  /// User login
  Future<bool> login(String username, String password) async {
    final user = userBox.get(username);

    if (user == null) {
      throw Exception('Username tidak ditemukan.');
    }

    final hashedPassword = _hashPassword(password);

    if (user.passwordHash == hashedPassword) {
      return true;
    } else {
      throw Exception('Password salah.');
    }
  }

  /// Save user session
  Future<void> saveSession(String username) async {
    await settingsBox.put('loggedInUser', username);
  }

  /// Logout user
  Future<void> logout() async {
    await settingsBox.delete('loggedInUser');
  }

  /// Check current session
  String? getSession() {
    return settingsBox.get('loggedInUser') as String?;
  }
}
