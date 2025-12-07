import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// Signaling Service for WebRTC signaling using Socket.IO
class SignalingService {
  static final SignalingService _instance = SignalingService._internal();
  factory SignalingService() => _instance;
  SignalingService._internal();

  IO.Socket? _socket;
  String? _baseUrl;
  String? _roomId;
  String? _userId;
  String? _socketId;
  
  // Callbacks
  Function(RTCSessionDescription, String)? onOffer; // offer, fromSocketId
  Function(RTCSessionDescription, String)? onAnswer; // answer, fromSocketId
  Function(RTCIceCandidate, String)? onIceCandidate; // candidate, fromSocketId
  Function(String, String)? onUserJoined; // userId, socketId
  Function(String, String)? onUserLeft; // userId, socketId
  Function(String, String, String, String)? onMatched; // roomId, userId, matchedUserId, matchedSocketId
  Function()? onSearching; // searching for match
  Function()? onMatchingStopped; // matching stopped
  Function(String)? onError;
  Function()? onConnected;
  Function()? onDisconnected;

  bool _isConnected = false;
  bool _isConnecting = false;

  /// Initialize signaling service and connect to Socket.IO server
  Future<void> initialize({String? baseUrl}) async {
    _baseUrl = baseUrl ?? 'http://localhost:3000';
    
    if (_socket != null && _socket!.connected) {
      debugPrint('Socket already connected');
      return;
    }

    if (_isConnecting) {
      debugPrint('Connection already in progress');
      return;
    }

    _isConnecting = true;

    try {
      debugPrint('Connecting to signaling server: $_baseUrl');
      
      _socket = IO.io(
        _baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionDelayMax(5000)
            .setReconnectionAttempts(5)
            .build(),
      );

      _setupEventHandlers();
      
      // Wait for connection
      await _waitForConnection();
      
      _isConnecting = false;
      debugPrint('Signaling Service initialized and connected');
    } catch (e) {
      _isConnecting = false;
      debugPrint('Error initializing signaling service: $e');
      onError?.call('Failed to connect to signaling server: $e');
      rethrow;
    }
  }

  /// Wait for socket connection
  Future<void> _waitForConnection() async {
    if (_socket == null) return;

    final completer = Completer<void>();
    Timer? timeoutTimer;
    bool isCompleted = false;
    late void Function(dynamic) onConnect;
    late void Function(dynamic) onConnectError;

    void cleanup() {
      if (!isCompleted) {
        _socket!.off('connect', onConnect);
        _socket!.off('connect_error', onConnectError);
      }
    }

    onConnectError = (_) {
      if (!isCompleted) {
        isCompleted = true;
        completer.completeError('Connection failed');
        timeoutTimer?.cancel();
        cleanup();
      }
    };

    onConnect = (_) {
      if (!isCompleted) {
        isCompleted = true;
        completer.complete();
        timeoutTimer?.cancel();
        cleanup();
      }
    };

    _socket!.on('connect', onConnect);
    _socket!.on('connect_error', onConnectError);

    timeoutTimer = Timer(const Duration(seconds: 10), () {
      if (!isCompleted) {
        isCompleted = true;
        completer.completeError('Connection timeout');
        cleanup();
      }
    });

    try {
      await completer.future;
    } catch (e) {
      cleanup();
      rethrow;
    }
  }

  /// Setup Socket.IO event handlers
  void _setupEventHandlers() {
    if (_socket == null) return;

    // Connection events
    _socket!.onConnect((_) {
      _isConnected = true;
      _socketId = _socket!.id;
      debugPrint('Connected to signaling server. Socket ID: $_socketId');
      onConnected?.call();
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _socketId = null;
      debugPrint('Disconnected from signaling server');
      onDisconnected?.call();
    });

    _socket!.onError((error) {
      debugPrint('Socket error: $error');
      onError?.call('Socket error: $error');
    });

    // Room events
    _socket!.on('joined-room', (data) {
      debugPrint('Joined room: $data');
      // Room joined successfully
    });

    _socket!.on('user-joined', (data) {
      final userId = data['userId'] as String?;
      final socketId = data['socketId'] as String?;
      if (userId != null && socketId != null) {
        debugPrint('User joined: $userId ($socketId)');
        onUserJoined?.call(userId, socketId);
      }
    });

    _socket!.on('user-left', (data) {
      final userId = data['userId'] as String?;
      final socketId = data['socketId'] as String?;
      if (userId != null && socketId != null) {
        debugPrint('User left: $userId ($socketId)');
        onUserLeft?.call(userId, socketId);
      }
    });

    // WebRTC signaling events
    _socket!.on('offer', (data) {
      try {
        final offerData = data['offer'] as Map<String, dynamic>?;
        final fromSocketId = data['fromSocketId'] as String?;
        
        if (offerData != null && fromSocketId != null) {
          final offer = RTCSessionDescription(
            offerData['sdp'] as String? ?? '',
            offerData['type'] as String? ?? 'offer',
          );
          debugPrint('Received offer from $fromSocketId');
          onOffer?.call(offer, fromSocketId);
        }
      } catch (e) {
        debugPrint('Error handling offer: $e');
      }
    });

    _socket!.on('answer', (data) {
      try {
        final answerData = data['answer'] as Map<String, dynamic>?;
        final fromSocketId = data['fromSocketId'] as String?;
        
        if (answerData != null && fromSocketId != null) {
          final answer = RTCSessionDescription(
            answerData['sdp'] as String? ?? '',
            answerData['type'] as String? ?? 'answer',
          );
          debugPrint('Received answer from $fromSocketId');
          onAnswer?.call(answer, fromSocketId);
        }
      } catch (e) {
        debugPrint('Error handling answer: $e');
      }
    });

    _socket!.on('ice-candidate', (data) {
      try {
        final candidateData = data['candidate'] as Map<String, dynamic>?;
        final fromSocketId = data['fromSocketId'] as String?;
        
        if (candidateData != null && fromSocketId != null) {
          final candidate = RTCIceCandidate(
            candidateData['candidate'] as String? ?? '',
            candidateData['sdpMid'] as String?,
            candidateData['sdpMLineIndex'] as int? ?? 0,
          );
          debugPrint('Received ICE candidate from $fromSocketId');
          onIceCandidate?.call(candidate, fromSocketId);
        }
      } catch (e) {
        debugPrint('Error handling ICE candidate: $e');
      }
    });

    // Error events
    _socket!.on('error', (data) {
      final message = data['message'] as String? ?? 'Unknown error';
      debugPrint('Server error: $message');
      onError?.call(message);
    });

    // Health check
    _socket!.on('pong', (_) {
      debugPrint('Received pong from server');
    });
    
    // Random matching events (Azar/Omegle style)
    _socket!.on('matched', (data) {
      final roomId = data['roomId'] as String?;
      final userId = data['userId'] as String?;
      final matchedUserId = data['matchedUserId'] as String?;
      final matchedSocketId = data['matchedSocketId'] as String?;
      if (roomId != null && userId != null && matchedUserId != null && matchedSocketId != null) {
        debugPrint('Matched with user: $matchedUserId in room: $roomId');
        onMatched?.call(roomId, userId, matchedUserId, matchedSocketId);
      }
    });
    
    _socket!.on('searching', (data) {
      debugPrint('Searching for match...');
      onSearching?.call();
    });
    
    _socket!.on('matching-stopped', (_) {
      debugPrint('Matching stopped');
      onMatchingStopped?.call();
    });
    
    _socket!.on('partner-disconnected', (_) {
      debugPrint('Partner disconnected');
      onUserLeft?.call('', '');
    });
  }

  /// Join a room
  Future<void> joinRoom(String roomId, String userId) async {
    if (_socket == null || !_isConnected) {
      throw Exception('Not connected to signaling server');
    }

    _roomId = roomId;
    _userId = userId;
    
    try {
      debugPrint('Joining room: $roomId as user: $userId');
      
      _socket!.emit('join-room', {
        'roomId': roomId,
        'userId': userId,
      });
      
      // Wait a bit for server response
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      debugPrint('Error joining room: $e');
      onError?.call('Failed to join room: $e');
      rethrow;
    }
  }

  /// Leave room
  Future<void> leaveRoom() async {
    if (_socket == null || !_isConnected) {
      return;
    }

    try {
      _socket!.emit('leave-room');
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Error leaving room: $e');
    }

    _roomId = null;
    _userId = null;
    debugPrint('Left room');
  }

  /// Send offer
  Future<void> sendOffer(RTCSessionDescription offer, {String? targetSocketId}) async {
    if (_socket == null || !_isConnected || _roomId == null) {
      throw Exception('Not connected to room');
    }

    try {
      debugPrint('Sending offer to room: $_roomId${targetSocketId != null ? ' (target: $targetSocketId)' : ''}');
      
      _socket!.emit('offer', {
        'offer': {
          'type': offer.type,
          'sdp': offer.sdp,
        },
        'roomId': _roomId,
        'targetSocketId': targetSocketId,
      });
      
    } catch (e) {
      debugPrint('Error sending offer: $e');
      onError?.call('Failed to send offer: $e');
      rethrow;
    }
  }

  /// Send answer
  Future<void> sendAnswer(RTCSessionDescription answer, {String? targetSocketId}) async {
    if (_socket == null || !_isConnected || _roomId == null) {
      throw Exception('Not connected to room');
    }

    try {
      debugPrint('Sending answer to room: $_roomId${targetSocketId != null ? ' (target: $targetSocketId)' : ''}');
      
      _socket!.emit('answer', {
        'answer': {
          'type': answer.type,
          'sdp': answer.sdp,
        },
        'roomId': _roomId,
        'targetSocketId': targetSocketId,
      });
      
    } catch (e) {
      debugPrint('Error sending answer: $e');
      onError?.call('Failed to send answer: $e');
      rethrow;
    }
  }

  /// Send ICE candidate
  Future<void> sendIceCandidate(RTCIceCandidate candidate, {String? targetSocketId}) async {
    if (_socket == null || !_isConnected || _roomId == null) {
      return; // Don't throw, ICE candidates are optional
    }

    try {
      _socket!.emit('ice-candidate', {
        'candidate': {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        },
        'roomId': _roomId,
        'targetSocketId': targetSocketId,
      });
      
    } catch (e) {
      debugPrint('Error sending ICE candidate: $e');
      // Don't throw, ICE candidates can fail
    }
  }

  /// Start random matching (Azar/Omegle style)
  Future<void> startMatching(String userId, {Map<String, dynamic>? preferences}) async {
    if (_socket == null || !_isConnected) {
      throw Exception('Not connected to signaling server');
    }

    try {
      debugPrint('Starting random matching for user: $userId');
      
      _socket!.emit('start-matching', {
        'userId': userId,
        'preferences': preferences ?? {},
      });
      
      // Wait a bit for server response
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      debugPrint('Error starting matching: $e');
      onError?.call('Failed to start matching: $e');
      rethrow;
    }
  }

  /// Stop random matching
  Future<void> stopMatching() async {
    if (_socket == null || !_isConnected) {
      return;
    }

    try {
      _socket!.emit('stop-matching');
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Error stopping matching: $e');
    }
  }

  /// Request next match
  Future<void> nextMatch(String userId, {Map<String, dynamic>? preferences}) async {
    if (_socket == null || !_isConnected) {
      throw Exception('Not connected to signaling server');
    }

    try {
      debugPrint('Requesting next match for user: $userId');
      
      _socket!.emit('next-match', {
        'userId': userId,
        'preferences': preferences ?? {},
      });
      
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      debugPrint('Error requesting next match: $e');
      onError?.call('Failed to request next match: $e');
      rethrow;
    }
  }

  /// Check if connected
  bool get isConnected => _isConnected && _socket != null && _socket!.connected;

  /// Get current room ID
  String? get roomId => _roomId;

  /// Get current user ID
  String? get userId => _userId;

  /// Get socket ID
  String? get socketId => _socketId;

  /// Get server URL
  String? get baseUrl => _baseUrl;

  /// Dispose resources
  void dispose() {
    leaveRoom();
    
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
    
    _isConnected = false;
    _isConnecting = false;
    _roomId = null;
    _userId = null;
    _socketId = null;
    debugPrint('Signaling Service disposed');
  }
}
