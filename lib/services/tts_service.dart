import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// TTS (Text-to-Speech) Service for real-time audio generation
class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  WebSocketChannel? _channel;
  String? _baseUrl;
  String? _userId;
  String? _roomId;
  
  bool _isConnected = false;
  bool _isConnecting = false;

  // Callbacks
  Function(Uint8List, String)? onAudioGenerated; // audio bytes, text
  Function(String)? onError;
  Function()? onConnected;
  Function()? onDisconnected;

  /// Initialize TTS service
  Future<void> initialize({
    String? baseUrl,
    String? userId,
    String? roomId,
  }) async {
    _baseUrl = baseUrl ?? 'ws://localhost:8002';
    _userId = userId;
    _roomId = roomId;

    if (_isConnected || _isConnecting) {
      debugPrint('TTS Service already connected or connecting');
      return;
    }

    _isConnecting = true;

    try {
      final wsUrl = '$_baseUrl/ws/tts/$_userId';
      debugPrint('Connecting to TTS service: $wsUrl');
      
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
      
      debugPrint('TTS Service connected');
    } catch (e) {
      _isConnecting = false;
      debugPrint('Error connecting to TTS service: $e');
      onError?.call('Failed to connect to TTS service: $e');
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
            debugPrint('TTS service connected: ${data['user_id']}');
            break;

          case 'tts_audio':
            final audioBase64 = data['audio_data'] as String?;
            final text = data['text'] as String?;
            if (audioBase64 != null) {
              try {
                final audioBytes = base64Decode(audioBase64);
                debugPrint('TTS audio received: ${audioBytes.length} bytes');
                onAudioGenerated?.call(audioBytes, text ?? '');
              } catch (e) {
                debugPrint('Error decoding TTS audio: $e');
              }
            }
            break;

          case 'error':
            final errorMsg = data['message'] as String? ?? 'Unknown error';
            debugPrint('TTS error: $errorMsg');
            onError?.call(errorMsg);
            break;

          case 'pong':
            debugPrint('TTS pong received');
            break;
        }
      }
    } catch (e) {
      debugPrint('Error handling TTS message: $e');
    }
  }

  /// Handle WebSocket errors with retry mechanism
  void _handleError(dynamic error) {
    debugPrint('TTS WebSocket error: $error');
    onError?.call('TTS connection error: $error');
    _isConnected = false;
    
    // Auto-reconnect after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected && _baseUrl != null && _userId != null) {
        debugPrint('Attempting to reconnect TTS service...');
        initialize(
          baseUrl: _baseUrl,
          userId: _userId,
          roomId: _roomId,
        ).catchError((e) {
          debugPrint('TTS reconnection failed: $e');
        });
      }
    });
  }

  /// Handle WebSocket disconnect
  void _handleDisconnect() {
    debugPrint('TTS WebSocket disconnected');
    _isConnected = false;
    onDisconnected?.call();
  }

  /// Generate TTS audio from text
  Future<void> generateAudio({
    required String text,
    required String language,
    String? voiceId,
  }) async {
    if (!_isConnected || _channel == null) {
      debugPrint('TTS service not connected');
      return;
    }

    try {
      final message = jsonEncode({
        'type': 'tts',
        'text': text,
        'language': language,
        if (voiceId != null) 'voice_id': voiceId,
        'room_id': _roomId,
      });

      _channel!.sink.add(message);
      debugPrint('TTS request sent: $text ($language)');
    } catch (e) {
      debugPrint('Error sending TTS request: $e');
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
    
    debugPrint('TTS Service disposed');
  }
}

