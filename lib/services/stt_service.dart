import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// STT (Speech-to-Text) Service for real-time audio transcription
class STTService {
  static final STTService _instance = STTService._internal();
  factory STTService() => _instance;
  STTService._internal();

  WebSocketChannel? _channel;
  String? _baseUrl;
  String? _userId;
  String? _roomId;
  String? _language;

  bool _isConnected = false;
  bool _isConnecting = false;

  // Callbacks
  Function(String)? onTranscription; // transcription text
  Function(String)? onError;
  Function()? onConnected;
  Function()? onDisconnected;

  // Audio buffer - ULTRA OPTIMIZED: 0.3 seconds (aggressive latency reduction)
  // 0.3s for minimum latency - may miss very short words but significantly faster (1.5s target)
  final List<Uint8List> _audioBuffer = [];
  int _bufferSize = 0;
  final int _maxBufferSize =
      (16000 * 0.3 * 2).round(); // ~0.3 second at 16kHz, 16-bit, mono
  int _chunkCount = 0; // Track chunk count for early processing

  /// Initialize STT service
  Future<void> initialize({
    String? baseUrl,
    String? userId,
    String? roomId,
    String? language,
  }) async {
    _baseUrl = baseUrl ?? 'ws://localhost:8000';
    _userId = userId;
    _roomId = roomId;
    _language = language ?? 'en';

    if (_isConnected || _isConnecting) {
      debugPrint('STT Service already connected or connecting');
      return;
    }

    _isConnecting = true;

    try {
      final wsUrl = '$_baseUrl/ws/stt/$_userId';
      debugPrint('Connecting to STT service: $wsUrl');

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

      debugPrint('STT Service connected');
    } catch (e) {
      _isConnecting = false;
      debugPrint('Error connecting to STT service: $e');
      onError?.call('Failed to connect to STT service: $e');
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
            debugPrint('STT service connected: ${data['user_id']}');
            break;

          case 'transcription':
            final text = data['text'] as String?;
            if (text != null && text.isNotEmpty) {
              debugPrint('Transcription received: $text');
              onTranscription?.call(text);
            }
            break;

          case 'error':
            final errorMsg = data['message'] as String? ?? 'Unknown error';
            debugPrint('STT error: $errorMsg');
            onError?.call(errorMsg);
            break;

          case 'pong':
            debugPrint('STT pong received');
            break;
        }
      }
    } catch (e) {
      debugPrint('Error handling STT message: $e');
    }
  }

  /// Handle WebSocket errors with retry mechanism
  void _handleError(dynamic error) {
    debugPrint('STT WebSocket error: $error');
    onError?.call('STT connection error: $error');
    _isConnected = false;

    // Auto-reconnect after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected && _baseUrl != null && _userId != null) {
        debugPrint('Attempting to reconnect STT service...');
        initialize(
          baseUrl: _baseUrl,
          userId: _userId,
          roomId: _roomId,
          language: _language,
        ).catchError((e) {
          debugPrint('STT reconnection failed: $e');
        });
      }
    });
  }

  /// Handle WebSocket disconnect
  void _handleDisconnect() {
    debugPrint('STT WebSocket disconnected');
    _isConnected = false;
    onDisconnected?.call();
  }

  /// Send audio chunk for transcription
  Future<void> sendAudioChunk(Uint8List audioBytes) async {
    if (!_isConnected || _channel == null) {
      return;
    }

    try {
      // Add to buffer
      _audioBuffer.add(audioBytes);
      _bufferSize += audioBytes.length;
      _chunkCount++;

      // ULTRA OPTIMIZED: Send every 0.3s OR every 3 chunks (whichever comes first)
      // Aggressive early processing for minimum latency (1.5s target)
      final shouldFlush = _bufferSize >= _maxBufferSize || _chunkCount >= 3;

      if (shouldFlush) {
        await _flushBuffer();
        _chunkCount = 0;
      }
    } catch (e) {
      debugPrint('Error sending audio chunk: $e');
    }
  }

  /// Flush audio buffer and get transcription
  Future<void> flushBuffer() async {
    if (_audioBuffer.isEmpty) return;
    await _flushBuffer();
  }

  Future<void> _flushBuffer() async {
    if (!_isConnected || _channel == null || _audioBuffer.isEmpty) {
      return;
    }

    try {
      // Combine audio chunks
      final combinedAudio = Uint8List(_bufferSize);
      int offset = 0;
      for (final chunk in _audioBuffer) {
        combinedAudio.setRange(offset, offset + chunk.length, chunk);
        offset += chunk.length;
      }

      // Encode to base64
      final audioBase64 = base64Encode(combinedAudio);

      // Send to STT service
      final message = jsonEncode({
        'type': 'audio_chunk',
        'audio_data': audioBase64,
        'room_id': _roomId,
        'language': _language,
      });

      _channel!.sink.add(message);

      // Clear buffer
      _audioBuffer.clear();
      _bufferSize = 0;

      debugPrint('Audio buffer flushed (${combinedAudio.length} bytes)');
    } catch (e) {
      debugPrint('Error flushing audio buffer: $e');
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

  /// Update language
  void setLanguage(String language) {
    _language = language;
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

  /// Get current language
  String? get language => _language;

  /// Dispose resources
  void dispose() {
    flushBuffer();

    if (_channel != null) {
      _channel!.sink.close();
      _channel = null;
    }

    _audioBuffer.clear();
    _bufferSize = 0;
    _isConnected = false;
    _isConnecting = false;
    _userId = null;
    _roomId = null;
    _language = null;

    debugPrint('STT Service disposed');
  }
}
