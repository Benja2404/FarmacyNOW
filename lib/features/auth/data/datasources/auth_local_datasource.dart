import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalDataSource {
  static const _userIdKey = 'auth_user_id';
  static const _idTokenKey = 'auth_id_token';

  final SharedPreferences sharedPreferences;

  AuthLocalDataSource({required this.sharedPreferences});

  Future<void> saveCurrentUserId(String userId) async {
    await sharedPreferences.setString(_userIdKey, userId);
  }

  Future<void> saveIdToken(String idToken) async {
    await sharedPreferences.setString(_idTokenKey, idToken);
  }

  String? getCurrentUserId() {
    return sharedPreferences.getString(_userIdKey);
  }

  String? getCurrentIdToken() {
    return sharedPreferences.getString(_idTokenKey);
  }

  Future<void> clearSession() async {
    await sharedPreferences.remove(_userIdKey);
    await sharedPreferences.remove(_idTokenKey);
  }
}
