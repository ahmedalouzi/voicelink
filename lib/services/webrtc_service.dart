import 'dart:async';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter/foundation.dart';

/// WebRTC Service for handling peer-to-peer video/audio connections
class WebRTCService {
  static final WebRTCService _instance = WebRTCService._internal();
  factory WebRTCService() => _instance;
  WebRTCService._internal();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  // Callbacks
  Function(MediaStream)? onRemoteStream;
  Function(RTCIceCandidate)? onIceCandidate;
  Function(String)? onConnectionStateChanged;
  Function(String)? onError;

  bool _isInitialized = false;
  bool _isCallActive = false;

  // Configuration
  final Map<String, dynamic> _configuration = {
    'iceServers': [
      {
        'urls': [
          'stun:stun.l.google.com:19302',
          'stun:stun1.l.google.com:19302',
        ]
      },
      // Add your TURN servers here if needed
      // {
      //   'urls': 'turn:your-turn-server.com:3478',
      //   'username': 'username',
      //   'credential': 'password'
      // }
    ]
  };

  /// Initialize WebRTC service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Create peer connection
      _peerConnection = await createPeerConnection(_configuration);

      // Set up event handlers
      _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
        debugPrint('ICE Candidate: ${candidate.candidate}');
        onIceCandidate?.call(candidate);
      };

      _peerConnection!.onConnectionState = (RTCPeerConnectionState state) {
        debugPrint('Connection State: $state');
        onConnectionStateChanged?.call(state.toString());

        if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
          _isCallActive = true;
        } else if (state ==
                RTCPeerConnectionState.RTCPeerConnectionStateDisconnected ||
            state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
            state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
          _isCallActive = false;
        }
      };

      _peerConnection!.onTrack = (RTCTrackEvent event) {
        debugPrint('Remote track received: ${event.track.kind}');
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          onRemoteStream?.call(_remoteStream!);
        }
      };

      _isInitialized = true;
      debugPrint('WebRTC Service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing WebRTC: $e');
      onError?.call('Failed to initialize WebRTC: $e');
      rethrow;
    }
  }

  /// Get user media (camera and microphone)
  Future<MediaStream> getUserMedia({
    bool audio = true,
    bool video = true,
    bool facingMode = true, // true = front, false = back
  }) async {
    try {
      // Web-specific: Check if running on web
      if (kIsWeb) {
        // On web, try to get available devices first
        try {
          final devices = await navigator.mediaDevices.enumerateDevices();
          debugPrint('Available devices: ${devices.length}');

          // Check if audio devices are available
          final hasAudioDevices =
              devices.any((device) => device.kind == 'audioinput');
          final hasVideoDevices =
              devices.any((device) => device.kind == 'videoinput');

          debugPrint('Has audio devices: $hasAudioDevices');
          debugPrint('Has video devices: $hasVideoDevices');

          // If no devices found, try with minimal constraints
          if (!hasAudioDevices && audio) {
            debugPrint('No audio devices found, trying without audio');
            audio = false;
          }
          if (!hasVideoDevices && video) {
            debugPrint('No video devices found, trying without video');
            video = false;
          }
        } catch (e) {
          debugPrint('Error enumerating devices: $e');
          // Continue with original constraints
        }
      }

      final Map<String, dynamic> constraints = {
        'audio': audio
            ? {
                'echoCancellation': true,
                'noiseSuppression': true,
                'autoGainControl': true,
              }
            : false,
        'video': video
            ? {
                'facingMode': facingMode ? 'user' : 'environment',
                'width': {'ideal': 1280},
                'height': {'ideal': 720},
              }
            : false,
      };

      _localStream = await navigator.mediaDevices.getUserMedia(constraints);
      debugPrint('User media obtained: Audio=$audio, Video=$video');

      // Add tracks to peer connection
      if (_peerConnection != null && _localStream != null) {
        _localStream!.getTracks().forEach((track) {
          _peerConnection!.addTrack(track, _localStream!);
        });
      }

      return _localStream!;
    } catch (e) {
      debugPrint('Error getting user media: $e');

      // Provide user-friendly error messages
      String errorMessage;
      if (kIsWeb) {
        if (e.toString().contains('NotFoundError') ||
            e.toString().contains('device not found')) {
          errorMessage =
              'Camera or microphone not found. Please check your device connections and browser permissions.';
        } else if (e.toString().contains('NotAllowedError') ||
            e.toString().contains('permission')) {
          errorMessage =
              'Camera/microphone permission denied. Please allow access in your browser settings.';
        } else if (e.toString().contains('NotReadableError')) {
          errorMessage =
              'Camera or microphone is already in use by another application.';
        } else {
          errorMessage =
              'Failed to access camera/microphone. Please check your browser permissions and try again.';
        }
      } else {
        errorMessage = 'Failed to access camera/microphone: $e';
      }

      onError?.call(errorMessage);
      rethrow;
    }
  }

  /// Create offer for peer connection
  Future<RTCSessionDescription> createOffer() async {
    if (_peerConnection == null) {
      throw Exception('Peer connection not initialized');
    }

    try {
      final offer = await _peerConnection!.createOffer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': true,
      });

      await _peerConnection!.setLocalDescription(offer);
      debugPrint('Offer created: ${offer.sdp}');
      return offer;
    } catch (e) {
      debugPrint('Error creating offer: $e');
      onError?.call('Failed to create offer: $e');
      rethrow;
    }
  }

  /// Create answer for peer connection
  Future<RTCSessionDescription> createAnswer() async {
    if (_peerConnection == null) {
      throw Exception('Peer connection not initialized');
    }

    try {
      final answer = await _peerConnection!.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': true,
      });

      await _peerConnection!.setLocalDescription(answer);
      debugPrint('Answer created: ${answer.sdp}');
      return answer;
    } catch (e) {
      debugPrint('Error creating answer: $e');
      onError?.call('Failed to create answer: $e');
      rethrow;
    }
  }

  /// Set remote description
  Future<void> setRemoteDescription(RTCSessionDescription description) async {
    if (_peerConnection == null) {
      throw Exception('Peer connection not initialized');
    }

    try {
      await _peerConnection!.setRemoteDescription(description);
      debugPrint('Remote description set: ${description.type}');
    } catch (e) {
      debugPrint('Error setting remote description: $e');
      onError?.call('Failed to set remote description: $e');
      rethrow;
    }
  }

  /// Add ICE candidate
  Future<void> addIceCandidate(RTCIceCandidate candidate) async {
    if (_peerConnection == null) {
      throw Exception('Peer connection not initialized');
    }

    try {
      await _peerConnection!.addCandidate(candidate);
      debugPrint('ICE candidate added: ${candidate.candidate}');
    } catch (e) {
      debugPrint('Error adding ICE candidate: $e');
      // Don't throw, ICE candidates can fail sometimes
    }
  }

  /// Toggle audio (mute/unmute)
  Future<void> toggleAudio(bool enabled) async {
    if (_localStream != null) {
      _localStream!.getAudioTracks().forEach((track) {
        track.enabled = enabled;
      });
      debugPrint('Audio ${enabled ? "enabled" : "disabled"}');
    }
  }

  /// Toggle video (camera on/off)
  Future<void> toggleVideo(bool enabled) async {
    if (_localStream != null) {
      _localStream!.getVideoTracks().forEach((track) {
        track.enabled = enabled;
      });
      debugPrint('Video ${enabled ? "enabled" : "disabled"}');
    }
  }

  /// Add TTS audio track to peer connection for remote transmission
  /// This allows translated audio to be sent to the remote peer
  ///
  /// NOTE: Flutter WebRTC doesn't directly support creating audio tracks from MP3 bytes.
  /// This implementation plays TTS audio locally and mixes it with microphone audio.
  /// For true remote transmission, you would need to:
  /// 1. Decode MP3 to PCM using audio decoder
  /// 2. Create MediaStreamTrack from PCM data
  /// 3. Add track to peer connection
  ///
  /// Current approach: TTS audio plays locally via just_audio.
  /// The remote peer will hear the translated speech through the microphone
  /// if the local device plays TTS audio loud enough to be picked up by mic.
  ///
  /// Better solution for production: Use audio mixing service or
  /// implement custom MediaStreamTrack creation from PCM data.
  Future<void> addTTSAudioTrack(Uint8List audioBytes) async {
    if (_peerConnection == null) {
      debugPrint('Cannot add TTS track: Peer connection not initialized');
      return;
    }

    try {
      // For now, TTS audio is played locally
      // The audio will be picked up by the microphone if played loud enough
      // This is a workaround until proper audio mixing is implemented

      debugPrint(
          'TTS audio received (${audioBytes.length} bytes) - playing locally');
      debugPrint(
          'NOTE: For remote transmission, TTS audio needs to be mixed with microphone audio');
      debugPrint(
          'Current: TTS plays locally, remote peer may hear it through mic if volume is high');

      // TODO: Implement proper audio mixing:
      // 1. Decode MP3 to PCM (using audioplayers or similar)
      // 2. Mix PCM with microphone audio
      // 3. Send mixed audio via WebRTC
      //
      // Alternative: Use Web Audio API (web only) to create MediaStreamTrack
      // from PCM data and add to peer connection
    } catch (e) {
      debugPrint('Error adding TTS audio track: $e');
    }
  }

  /// Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_localStream != null) {
      final videoTracks = _localStream!.getVideoTracks();
      if (videoTracks.isNotEmpty) {
        final videoTrack = videoTracks.first;
        await Helper.switchCamera(videoTrack);
        debugPrint('Camera switched');
      }
    }
  }

  /// Get local stream
  MediaStream? get localStream => _localStream;

  /// Get remote stream
  MediaStream? get remoteStream => _remoteStream;

  /// Check if call is active
  bool get isCallActive => _isCallActive;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// End call and cleanup
  Future<void> endCall() async {
    try {
      _isCallActive = false;

      // Stop local stream tracks
      _localStream?.getTracks().forEach((track) {
        track.stop();
      });

      // Stop remote stream tracks
      _remoteStream?.getTracks().forEach((track) {
        track.stop();
      });

      // Close peer connection
      await _peerConnection?.close();
      _peerConnection = null;

      // Dispose streams
      await _localStream?.dispose();
      await _remoteStream?.dispose();
      _localStream = null;
      _remoteStream = null;

      debugPrint('Call ended and resources cleaned up');
    } catch (e) {
      debugPrint('Error ending call: $e');
    }
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await endCall();
    _isInitialized = false;
  }
}
