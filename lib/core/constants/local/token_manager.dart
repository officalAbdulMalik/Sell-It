import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  TokenManager._();
  static final TokenManager instance = TokenManager._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _prefs.reload();
  }

  Future<void> saveToken(String token) async {
    await _prefs.setString('auth_token', token);
    await _prefs.setString('token', token);
    debugPrint('=== AUTH_TOKEN === $token');
  }

  String? getToken() {
    final token = _prefs.getString('auth_token');
    debugPrint('=== AUTH_TOKEN === $token');
    if (token != null && token.isNotEmpty) return token;
    debugPrint('=== AUTH_TOKEN === $token');
    return _prefs.getString('token');
  }

  bool isTokenExpired() {
    final token = getToken();
    if (token == null || token.isEmpty) return true;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payload) as Map<String, dynamic>;
      if (map['exp'] == null) return false;
      final exp = map['exp'] as int;
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (_) {
      return false;
    }
  }

  bool hasToken() {
    final token = getToken();
    if (token == null || token.isEmpty) return false;
    return !isTokenExpired();
  }

  Future<void> clearToken() async {
    await _prefs.remove('auth_token');
    await _prefs.remove('token');
  }
}
