
class SessionManager {
  static String? _token;

  static Future<void> setToken(String token) async {
    _token = token;
  }

  static Future<String?> getToken() async {
    return _token;
  }

  static Future<void> clearToken() async {
    _token = null;
  }
}
