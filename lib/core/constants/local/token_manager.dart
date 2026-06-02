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
  }

  String? getToken() {
    return _prefs.getString('auth_token');
  }

  bool hasToken() {
    return getToken() != null && getToken()!.isNotEmpty;
  }

  Future<void> clearToken() async {
    await _prefs.remove('auth_token');
  }
}
