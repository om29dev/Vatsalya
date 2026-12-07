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

  static String get supabaseUrl {
    try {
      return dotenv.env['SUPABASE_URL'] ?? '';
    } catch (_) {
      return '';
    }
  }

  static String get supabaseAnonKey {
    try {
      return dotenv.env['SUPABASE_ANON_KEY'] ?? '';
    } catch (_) {
      return '';
    }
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
