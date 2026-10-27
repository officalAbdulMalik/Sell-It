import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  SharedPref._();
  static final SharedPref instance = SharedPref._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _prefs.reload();
  }

  Future<void> saveToken(String token) async {
    await _prefs.setString('token', token);
  }

  String? getToken() {
    return _prefs.getString('token');
  }

  Future<void> saveUser(String user) async {
    await _prefs.setString('user', user);
  }

  String? getUser() {
    return _prefs.getString('user');
  }

  Future<void> saveIsLogin(bool isLogin) async {
    await _prefs.setBool('isLogin', isLogin);
  }

  bool? getIsLogin() {
    return _prefs.getBool('isLogin');
  }

  Future<void> saveHasSeenOnboarding(bool hasSeen) async {
    await _prefs.setBool('hasSeenOnboarding', hasSeen);
  }

  bool getHasSeenOnboarding() {
    return _prefs.getBool('hasSeenOnboarding') ?? false;
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString('themeMode', themeMode);
  }

  String? getThemeMode() {
    return _prefs.getString('themeMode');
  }

  Future<void> saveLanguageCode(String languageCode) async {
    await _prefs.setString('languageCode', languageCode);
  }

  String? getLanguageCode() {
    return _prefs.getString('languageCode');
  }

  Future<void> clearAuth() async {
    await _prefs.remove('token');
    await _prefs.remove('user');
    await _prefs.remove('isLogin');
  }

  Future<void> blockUserLocal(String userId) async {
    final blockedList = _prefs.getStringList('blockedUsers') ?? [];
    if (!blockedList.contains(userId)) {
      blockedList.add(userId);
      await _prefs.setStringList('blockedUsers', blockedList);
    }
  }

  Future<void> unblockUserLocal(String userId) async {
    final blockedList = _prefs.getStringList('blockedUsers') ?? [];
    if (blockedList.contains(userId)) {
      blockedList.remove(userId);
      await _prefs.setStringList('blockedUsers', blockedList);
    }
  }

  bool isUserBlockedLocal(String userId) {
    final blockedList = _prefs.getStringList('blockedUsers') ?? [];
    return blockedList.contains(userId);
  }
}
