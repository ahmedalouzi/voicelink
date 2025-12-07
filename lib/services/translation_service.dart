import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Translation Service for real-time text translation
class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  WebSocketChannel? _channel;
  String? _baseUrl;
  String? _userId;
  String? _roomId;
  
  bool _isConnected = false;
  bool _isConnecting = false;

  // Callbacks
  Function(String, String)? onTranslation; // original, translated
  Function(String)? onError;
  Function()? onConnected;
  Function()? onDisconnected;

  /// Initialize Translation service
  Future<void> initialize({
    String? baseUrl,
    String? userId,
    String? roomId,
  }) async {
    _baseUrl = baseUrl ?? 'ws://localhost:8001';
    _userId = userId;
    _roomId = roomId;

    if (_isConnected || _isConnecting) {
      debugPrint('Translation Service already connected or connecting');
      return;
    }

    _isConnecting = true;

    try {
      final wsUrl = '$_baseUrl/ws/translate/$_userId';
      debugPrint('Connecting to Translation service: $wsUrl');
      
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      // Listen for messages
      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnect,
        cancelOnError: false,
      );

      // Wait a bit for connection
      await Future.delayed(const Duration(milliseconds: 500));
      
      _isConnected = true;
      _isConnecting = false;
      onConnected?.call();
      
      debugPrint('Translation Service connected');
    } catch (e) {
      _isConnecting = false;
      debugPrint('Error connecting to Translation service: $e');
      onError?.call('Failed to connect to Translation service: $e');
      rethrow;
    }
  }

  /// Handle WebSocket messages
  void _handleMessage(dynamic message) {
    try {
      if (message is String) {
        final data = jsonDecode(message) as Map<String, dynamic>;
        final type = data['type'] as String?;

        switch (type) {
          case 'connected':
            debugPrint('Translation service connected: ${data['user_id']}');
            break;

          case 'translation':
            final originalText = data['original_text'] as String?;
            final translatedText = data['translated_text'] as String?;
            if (originalText != null && translatedText != null) {
              debugPrint('Translation received: $originalText -> $translatedText');
              onTranslation?.call(originalText, translatedText);
            }
            break;

          case 'error':
            final errorMsg = data['message'] as String? ?? 'Unknown error';
            debugPrint('Translation error: $errorMsg');
            onError?.call(errorMsg);
            break;

          case 'pong':
            debugPrint('Translation pong received');
            break;
        }
      }
    } catch (e) {
      debugPrint('Error handling Translation message: $e');
    }
  }

  /// Handle WebSocket errors with retry mechanism
  void _handleError(dynamic error) {
    debugPrint('Translation WebSocket error: $error');
    onError?.call('Translation connection error: $error');
    _isConnected = false;
    
    // Auto-reconnect after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected && _baseUrl != null && _userId != null) {
        debugPrint('Attempting to reconnect Translation service...');
        initialize(
          baseUrl: _baseUrl,
          userId: _userId,
          roomId: _roomId,
        ).catchError((e) {
          debugPrint('Translation reconnection failed: $e');
        });
      }
    });
  }

  /// Handle WebSocket disconnect
  void _handleDisconnect() {
    debugPrint('Translation WebSocket disconnected');
    _isConnected = false;
    onDisconnected?.call();
  }

  /// Translate text
  Future<void> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (!_isConnected || _channel == null) {
      debugPrint('Translation service not connected');
      return;
    }

    try {
      final message = jsonEncode({
        'type': 'translate',
        'text': text,
        'source_language': sourceLanguage,
        'target_language': targetLanguage,
        'room_id': _roomId,
      });

      _channel!.sink.add(message);
      debugPrint('Translation request sent: $text ($sourceLanguage -> $targetLanguage)');
    } catch (e) {
      debugPrint('Error sending translation request: $e');
    }
  }

  /// Send ping for health check
  Future<void> ping() async {
    if (!_isConnected || _channel == null) return;

    try {
      _channel!.sink.add(jsonEncode({'type': 'ping'}));
    } catch (e) {
      debugPrint('Error sending ping: $e');
    }
  }

  /// Update room ID
  void setRoomId(String roomId) {
    _roomId = roomId;
  }

  /// Check if connected
  bool get isConnected => _isConnected;

  /// Get current user ID
  String? get userId => _userId;

  /// Get current room ID
  String? get roomId => _roomId;

  /// Dispose resources
  void dispose() {
    if (_channel != null) {
      _channel!.sink.close();
      _channel = null;
    }
    
    _isConnected = false;
    _isConnecting = false;
    _userId = null;
    _roomId = null;
    
    debugPrint('Translation Service disposed');
  }
}

