import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Env {
  static const String _geminiKeyPref = 'gemini_api_key';
  static String _cachedGeminiKey = '';

  static Future<void> loadRuntimeKeys() async {
    final prefs = await SharedPreferences.getInstance();
    _cachedGeminiKey = prefs.getString(_geminiKeyPref)?.trim() ?? '';
  }

  static Future<void> setGeminiApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(_geminiKeyPref);
    } else {
      await prefs.setString(_geminiKeyPref, trimmed);
    }
    _cachedGeminiKey = trimmed;
  }

  static String get apiBaseUrl {
    try {
      final envUrl = dotenv.env['API_BASE_URL'] ?? '';
      if (envUrl.isNotEmpty) return envUrl;
    } catch (_) {}
    return 'http://10.0.2.2:3000';
  }

  static String get geminiApiKey {
    if (_cachedGeminiKey.isNotEmpty) return _cachedGeminiKey;
    try {
      return dotenv.env['GEMINI_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }
}
