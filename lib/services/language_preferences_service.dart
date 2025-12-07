import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing user language preferences
class LanguagePreferencesService {
  static final LanguagePreferencesService _instance = LanguagePreferencesService._internal();
  factory LanguagePreferencesService() => _instance;
  LanguagePreferencesService._internal();

  static const String _keySourceLanguage = 'source_language';
  static const String _keyTargetLanguage = 'target_language';
  static const String _keyAutoDetect = 'auto_detect_language';

  // Default languages
  static const String defaultSourceLanguage = 'en';
  static const String defaultTargetLanguage = 'es';

  /// Get source language (user's speaking language)
  Future<String> getSourceLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keySourceLanguage) ?? defaultSourceLanguage;
    } catch (e) {
      debugPrint('Error getting source language: $e');
      return defaultSourceLanguage;
    }
  }

  /// Get target language (translation target)
  Future<String> getTargetLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyTargetLanguage) ?? defaultTargetLanguage;
    } catch (e) {
      debugPrint('Error getting target language: $e');
      return defaultTargetLanguage;
    }
  }

  /// Set source language
  Future<void> setSourceLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySourceLanguage, languageCode);
      debugPrint('Source language set to: $languageCode');
    } catch (e) {
      debugPrint('Error setting source language: $e');
    }
  }

  /// Set target language
  Future<void> setTargetLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyTargetLanguage, languageCode);
      debugPrint('Target language set to: $languageCode');
    } catch (e) {
      debugPrint('Error setting target language: $e');
    }
  }

  /// Get both languages
  Future<Map<String, String>> getLanguages() async {
    final source = await getSourceLanguage();
    final target = await getTargetLanguage();
    return {
      'source': source,
      'target': target,
    };
  }

  /// Set both languages
  Future<void> setLanguages({
    required String source,
    required String target,
  }) async {
    await Future.wait([
      setSourceLanguage(source),
      setTargetLanguage(target),
    ]);
  }

  /// Check if auto-detect is enabled
  Future<bool> isAutoDetectEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyAutoDetect) ?? true;
    } catch (e) {
      debugPrint('Error getting auto-detect setting: $e');
      return true;
    }
  }

  /// Set auto-detect setting
  Future<void> setAutoDetect(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAutoDetect, enabled);
    } catch (e) {
      debugPrint('Error setting auto-detect: $e');
    }
  }

  /// Reset to defaults
  Future<void> resetToDefaults() async {
    await setLanguages(
      source: defaultSourceLanguage,
      target: defaultTargetLanguage,
    );
    await setAutoDetect(true);
  }
}









