import 'package:flutter/foundation.dart';

/// Application configuration from environment variables
class AppConfig {
  static const String sttServerUrl = String.fromEnvironment(
    'STT_SERVER_URL',
    defaultValue: 'ws://localhost:8000',
  );

  static const String translationServerUrl = String.fromEnvironment(
    'TRANSLATION_SERVER_URL',
    defaultValue: 'ws://localhost:8001',
  );

  static const String ttsServerUrl = String.fromEnvironment(
    'TTS_SERVER_URL',
    defaultValue: 'ws://localhost:8002',
  );

  static const String signalingServerUrl = String.fromEnvironment(
    'SIGNALING_SERVER_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// Get WebSocket URL for STT service
  static String getSttWebSocketUrl(String userId) {
    return '$sttServerUrl/ws/stt/$userId';
  }

  /// Get WebSocket URL for Translation service
  static String getTranslationWebSocketUrl(String userId) {
    return '$translationServerUrl/ws/translate/$userId';
  }

  /// Get WebSocket URL for TTS service
  static String getTtsWebSocketUrl(String userId) {
    return '$ttsServerUrl/ws/tts/$userId';
  }

  /// Check if running in production
  static bool get isProduction {
    return !kDebugMode;
  }

  /// Get base URL for HTTP requests (remove ws:// or wss://)
  static String getHttpBaseUrl(String wsUrl) {
    return wsUrl.replaceFirst('ws://', 'http://').replaceFirst('wss://', 'https://');
  }

  /// Print configuration (for debugging)
  static void printConfig() {
    debugPrint('=== App Configuration ===');
    debugPrint('STT Server: $sttServerUrl');
    debugPrint('Translation Server: $translationServerUrl');
    debugPrint('TTS Server: $ttsServerUrl');
    debugPrint('Signaling Server: $signalingServerUrl');
    debugPrint('Production: $isProduction');
    debugPrint('========================');
  }
}









