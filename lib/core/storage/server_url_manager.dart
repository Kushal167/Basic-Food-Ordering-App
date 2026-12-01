import 'package:shared_preferences/shared_preferences.dart';

class ServerUrlManager {
  static const String _key = 'server_base_url'; // key name

  /// Saving Server Url (Triming trailing slashes)
  Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanUrl = url.trim().endsWith('/')
        ? url.trim().substring(0, url.trim().length - 1)
        : url.trim();

    await prefs.setString(_key, cleanUrl);
  }

  /// Getting the saved server URL
  Future<String> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? '';
  }
}

// Server url stored under the key 'server_base_url'
