import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/webrtc_service.dart';
import '../../services/signaling_service.dart';
import '../../services/stt_service.dart';
import '../../services/translation_service.dart';
import '../../services/tts_service.dart';
import '../../services/audio_capture_service.dart';
import '../../services/language_preferences_service.dart';
import './widgets/call_controls_widget.dart';
import './widgets/pip_video_widget.dart';
import './widgets/remote_video_widget.dart';
import './widgets/video_overlay_widget.dart';

class VideoCallInterface extends StatefulWidget {
  const VideoCallInterface({super.key});

  @override
  State<VideoCallInterface> createState() => _VideoCallInterfaceState();
}

class _VideoCallInterfaceState extends State<VideoCallInterface>
    with TickerProviderStateMixin {
  bool _isControlsVisible = true;
  bool _isMuted = false;
  bool _isCameraOn = true;
  bool _isSpeakerOn = true;
  bool _isRemoteVideoEnabled = true;
  bool _isRemoteSpeaking = false;
  bool _isInitializing = true;
  String? _errorMessage;
  String? _currentTranscription;
  String? _currentTranslation;

  late AnimationController _controlsAnimationController;
  late AnimationController _speakingAnimationController;

  final WebRTCService _webrtcService = WebRTCService();
  final SignalingService _signalingService = SignalingService();
  final STTService _sttService = STTService();
  final TranslationService _translationService = TranslationService();
  final TTSService _ttsService = TTSService();
  final AudioCaptureService _audioCaptureService = AudioCaptureService();
  late final AudioPlayer _ttsPlayer;
  final LanguagePreferencesService _languagePrefs =
      LanguagePreferencesService();

  // Language settings (loaded from preferences)
  String _sourceLanguage = 'en'; // User's language
  String _targetLanguage = 'es'; // Participant's language

  // Participant data
  final Map<String, dynamic> _participantData = {
    "name": "Maria Rodriguez",
    "userId": "mock-user-id-123",
    "avatar": "https://images.unsplash.com/photo-1706565029071-f8f70ce91e71",
    "semanticLabel":
        "Professional headshot of a woman with long dark hair wearing a white blazer, smiling at the camera against a neutral background",
    "isVideoEnabled": true,
    "language": "Spanish",
  };

  MediaStream? _localStream;
  MediaStream? _remoteStream;

  String? _roomId;
  String? _userId;
  bool _isCaller = false;
  bool _hasInitialized = false; // Flag to prevent multiple initializations

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _hideSystemUI();
    _ttsPlayer = AudioPlayer();
    // Don't access context here - moved to didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Only initialize once
    if (!_hasInitialized) {
      _hasInitialized = true;
      
      // Use post-frame callback to ensure context is fully available
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        
        // Get room ID and user ID from arguments (safe to access context here)
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        _roomId = args?['roomId'] as String?;
        _userId = args?['userId'] as String?;
        _isCaller = args?['isCaller'] as bool? ?? false;

        // Load language preferences
        _loadLanguagePreferences();

        // Initialize WebRTC after getting arguments
        _initializeWebRTC();
      });
    }
  }

  Future<void> _initializeWebRTC() async {
    try {
      // Initialize WebRTC service
      await _webrtcService.initialize();

      // Set up callbacks
      _webrtcService.onRemoteStream = (stream) {
        setState(() {
          _remoteStream = stream;
          _isRemoteVideoEnabled = stream.getVideoTracks().isNotEmpty;
        });
      };

      _webrtcService.onIceCandidate = (candidate) {
        _signalingService.sendIceCandidate(candidate);
      };

      _webrtcService.onConnectionStateChanged = (state) {
        debugPrint('Connection state: $state');
        if (state.contains('Connected')) {
          setState(() {
            _isInitializing = false;
          });
        }
      };

      _webrtcService.onError = (error) {
        setState(() {
          _errorMessage = error;
          _isInitializing = false;
        });
      };

      // Initialize signaling service
      await _signalingService.initialize(
        baseUrl: AppConfig.signalingServerUrl,
      );

      // Set up signaling callbacks
      _signalingService.onOffer = (offer, fromSocketId) async {
        debugPrint('Received offer from $fromSocketId');
        try {
          await _webrtcService.setRemoteDescription(offer);
          final answer = await _webrtcService.createAnswer();
          await _signalingService.sendAnswer(answer,
              targetSocketId: fromSocketId);
        } catch (e) {
          debugPrint('Error handling offer: $e');
          setState(() {
            _errorMessage = 'Failed to handle offer: $e';
          });
        }
      };

      _signalingService.onAnswer = (answer, fromSocketId) async {
        debugPrint('Received answer from $fromSocketId');
        try {
          await _webrtcService.setRemoteDescription(answer);
        } catch (e) {
          debugPrint('Error handling answer: $e');
          setState(() {
            _errorMessage = 'Failed to handle answer: $e';
          });
        }
      };

      _signalingService.onIceCandidate = (candidate, fromSocketId) async {
        debugPrint('Received ICE candidate from $fromSocketId');
        try {
          await _webrtcService.addIceCandidate(candidate);
        } catch (e) {
          debugPrint('Error handling ICE candidate: $e');
        }
      };

      _signalingService.onUserJoined = (userId, socketId) {
        debugPrint('User joined: $userId ($socketId)');
        // If we're the caller and another user joined, create offer
        if (_isCaller && userId != _userId) {
          debugPrint('Another user joined, creating offer...');
          _startCall();
        }
      };

      _signalingService.onError = (error) {
        debugPrint('Signaling error: $error');
        setState(() {
          _errorMessage = error;
        });
      };

      // Get user media (camera and microphone)
      // Try audio first (more likely to be available), then video if available
      _localStream = null;
      _isCameraOn = false;
      
      try {
        // First try: Audio only (most compatible)
        debugPrint('Attempting to get audio...');
        _localStream = await _webrtcService.getUserMedia(
          audio: true,
          video: false,
          facingMode: true,
        );
        debugPrint('Audio obtained successfully');
        setState(() {
          _isCameraOn = false;
          _isMuted = false;
        });
        
        // Then try to add video if available (non-blocking)
        try {
          final videoStream = await _webrtcService.getUserMedia(
            audio: false,
            video: true,
            facingMode: true,
          );
          // Add video tracks to existing stream
          if (mounted && _localStream != null) {
            videoStream.getVideoTracks().forEach((track) {
              _localStream!.addTrack(track);
            });
            setState(() {
              _isCameraOn = true;
            });
            debugPrint('Video added successfully');
          }
        } catch (videoError) {
          debugPrint('Video not available (expected if no camera): $videoError');
          // Continue without video - this is OK
        }
      } catch (audioError) {
        debugPrint('Failed to get audio: $audioError');
        // Try video only as last resort
        try {
          _localStream = await _webrtcService.getUserMedia(
            audio: false,
            video: true,
            facingMode: true,
          );
          setState(() {
            _isCameraOn = true;
            _isMuted = true; // No audio
          });
          debugPrint('Video-only mode enabled');
        } catch (videoError) {
          debugPrint('No media devices available: $videoError');
          // Continue without local media - user can still receive remote audio/video
          _localStream = null;
          setState(() {
            _isCameraOn = false;
            _isMuted = true;
          });
          debugPrint('Continuing without local media - receiving only mode');
        }
      }

      setState(() {
        _isInitializing = false;
      });

      // Join room using provided room ID and user ID
      if (_roomId != null && _userId != null) {
        await _signalingService.joinRoom(_roomId!, _userId!);

        // If caller, wait for other user to join, then create offer
        // If not caller, wait for offer from caller
        if (_isCaller) {
          // Caller will create offer when second user joins (handled in onUserJoined)
          debugPrint('Waiting for other user to join...');
        } else {
          // Receiver will wait for offer
          debugPrint('Waiting for offer from caller...');
        }
      } else {
        throw Exception('Room ID and User ID are required');
      }

      // Initialize STT, Translation, and TTS services
      await _initializeSTT();
      await _initializeTranslation();
      await _initializeTTS();

      _startAutoHideControls();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to initialize call: $e';
        _isInitializing = false;
      });
      debugPrint('Error initializing WebRTC: $e');
    }
  }

  Future<void> _startCall() async {
    try {
      if (!_signalingService.isConnected || _signalingService.roomId == null) {
        debugPrint('Not connected to room, skipping offer creation');
        return;
      }

      // Create offer
      final offer = await _webrtcService.createOffer();
      await _signalingService.sendOffer(offer);

      debugPrint('Offer created and sent');
    } catch (e) {
      debugPrint('Error starting call: $e');
      setState(() {
        _errorMessage = 'Failed to start call: $e';
      });
    }
  }

  Future<void> _initializeSTT() async {
    try {
      if (_roomId == null || _userId == null) {
        return;
      }

      // Initialize STT service
      await _sttService.initialize(
        baseUrl: AppConfig.sttServerUrl,
        userId: _userId!,
        roomId: _roomId!,
        language: _sourceLanguage,
      );

      // Set up STT callbacks - End-to-End Pipeline: STT → Translation → TTS
      _sttService.onTranscription = (text) {
        setState(() {
          _currentTranscription = text;
        });
        debugPrint('Transcription: $text');

        // Step 2: Translate the transcription
        if (text.isNotEmpty) {
          _translationService.translate(
            text: text,
            sourceLanguage: _sourceLanguage,
            targetLanguage: _targetLanguage,
          );
        }
      };

      _sttService.onError = (error) {
        debugPrint('STT error: $error');
      };

      _sttService.onConnected = () {
        debugPrint('STT service connected');
        // Start audio capture
        _startAudioCapture();
      };

      // Start audio capture for STT
      await _startAudioCapture();
    } catch (e) {
      debugPrint('Error initializing STT: $e');
      // Don't throw, STT is optional
    }
  }

  Future<void> _startAudioCapture() async {
    try {
      await _audioCaptureService.startCapture(
        onData: (audioData) {
          // Send audio chunk to STT service
          _sttService.sendAudioChunk(audioData);
        },
      );
      debugPrint('Audio capture started for STT');
    } catch (e) {
      debugPrint('Error starting audio capture: $e');
    }
  }

  Future<void> _initializeTranslation() async {
    try {
      if (_roomId == null || _userId == null) {
        return;
      }

      // Initialize Translation service
      await _translationService.initialize(
        baseUrl: AppConfig.translationServerUrl,
        userId: _userId!,
        roomId: _roomId!,
      );

      // Set up Translation callbacks
      _translationService.onTranslation = (originalText, translatedText) {
        setState(() {
          _currentTranslation = translatedText;
        });
        debugPrint('Translation: $originalText -> $translatedText');

        // Step 3: Generate TTS from translated text
        if (translatedText.isNotEmpty) {
          _ttsService.generateAudio(
            text: translatedText,
            language: _targetLanguage,
          );
        }
      };

      _translationService.onError = (error) {
        debugPrint('Translation error: $error');
      };

      _translationService.onConnected = () {
        debugPrint('Translation service connected');
      };
    } catch (e) {
      debugPrint('Error initializing Translation: $e');
      // Don't throw, Translation is optional
    }
  }

  Future<void> _initializeTTS() async {
    try {
      if (_roomId == null || _userId == null) {
        return;
      }

      // Initialize TTS service
      await _ttsService.initialize(
        baseUrl: AppConfig.ttsServerUrl,
        userId: _userId!,
        roomId: _roomId!,
      );

      // Set up TTS callbacks
      _ttsService.onAudioGenerated = (audioBytes, text) {
        debugPrint(
            'TTS audio generated: ${audioBytes.length} bytes for "$text"');
        // Play TTS audio locally
        _playTTSAudio(audioBytes, text);
        // Send TTS audio to remote peer via WebRTC
        _sendTTSAudioToRemote(audioBytes);
      };

      _ttsService.onError = (error) {
        debugPrint('TTS error: $error');
      };

      _ttsService.onConnected = () {
        debugPrint('TTS service connected');
      };
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
      // Don't throw, TTS is optional
    }
  }

  void _initializeAnimations() {
    _controlsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _speakingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  void _hideSystemUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _startAutoHideControls() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isControlsVisible) {
        _toggleControls();
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _isControlsVisible = !_isControlsVisible;
    });

    if (_isControlsVisible) {
      _controlsAnimationController.forward();
      _startAutoHideControls();
    } else {
      _controlsAnimationController.reverse();
    }
  }

  void _switchCamera() async {
    try {
      await _webrtcService.switchCamera();
      HapticFeedback.lightImpact();
    } catch (e) {
      debugPrint('Error switching camera: $e');
    }
  }

  void _toggleMute() async {
    setState(() {
      _isMuted = !_isMuted;
    });
    await _webrtcService.toggleAudio(!_isMuted);
    HapticFeedback.lightImpact();
  }

  void _toggleCamera() async {
    setState(() {
      _isCameraOn = !_isCameraOn;
    });
    await _webrtcService.toggleVideo(_isCameraOn);
    HapticFeedback.lightImpact();
  }

  void _toggleSpeaker() {
    setState(() {
      _isSpeakerOn = !_isSpeakerOn;
    });
    HapticFeedback.lightImpact();
  }

  void _openUserProfile() {
    // Navigate to user profile with the participant's userId
    Navigator.pushNamed(
      context,
      AppRoutes.userProfile,
      arguments: {
        'userId': _participantData['userId'],
        'isOwnProfile': false,
      },
    );
  }

  void _openLanguageSettings() async {
    // Navigate to language settings
    final result = await Navigator.pushNamed(context, '/language-settings');

    // Reload language preferences if settings were changed
    if (result == true) {
      await _loadLanguagePreferences();
      // Update STT language
      _sttService.setLanguage(_sourceLanguage);
    }
  }

  Future<void> _loadLanguagePreferences() async {
    try {
      final languages = await _languagePrefs.getLanguages();
      setState(() {
        _sourceLanguage = languages['source'] ?? 'en';
        _targetLanguage = languages['target'] ?? 'es';
      });
      debugPrint(
          'Language preferences loaded: $_sourceLanguage -> $_targetLanguage');
    } catch (e) {
      debugPrint('Error loading language preferences: $e');
    }
  }

  /// Play TTS audio locally
  Future<void> _playTTSAudio(Uint8List audioBytes, String text) async {
    try {
      // Stop any previous playback to avoid overlapping translations
      await _ttsPlayer.stop();

      // Load MP3 bytes into the audio player via data URI
      final dataUri = Uri.dataFromBytes(
        audioBytes,
        mimeType: 'audio/mpeg',
      );

      await _ttsPlayer.setUrl(dataUri.toString());
      await _ttsPlayer.play();

      debugPrint(
          'TTS audio playing locally (${audioBytes.length} bytes) for translated text: $text');
    } catch (e) {
      debugPrint('Error playing TTS audio: $e');
    }
  }

  /// Send TTS audio to remote peer via WebRTC
  /// This enables the remote user to hear the translated speech
  Future<void> _sendTTSAudioToRemote(Uint8List audioBytes) async {
    try {
      if (!_webrtcService.isCallActive) {
        debugPrint('Cannot send TTS audio: Call not active');
        return;
      }

      // Add TTS audio track to peer connection for remote transmission
      await _webrtcService.addTTSAudioTrack(audioBytes);

      debugPrint('TTS audio sent to remote peer (${audioBytes.length} bytes)');
    } catch (e) {
      debugPrint('Error sending TTS audio to remote: $e');
    }
  }

  void _endCall() {
    _showEndCallDialog();
  }

  void _showEndCallDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'End Call?',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          content: Text(
            'Are you sure you want to end this call with ${_participantData["name"]}?',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleEndCall();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'End Call',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleEndCall() async {
    // End WebRTC call
    await _webrtcService.endCall();
    await _signalingService.leaveRoom();

    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    // Navigate back to home dashboard
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home-dashboard',
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _audioCaptureService.stopCapture();
    _sttService.dispose();
    _translationService.dispose();
    _ttsService.dispose();
    _ttsPlayer.dispose();
    _webrtcService.endCall();
    _signalingService.dispose();
    _controlsAnimationController.dispose();
    _speakingAnimationController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.primaryColor,
              ),
              SizedBox(height: 3.h),
              Text(
                'Connecting...',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                SizedBox(height: 3.h),
                Text(
                  'Connection Error',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
                SizedBox(height: 2.h),
                Text(
                  _errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote participant video (full screen)
          RemoteVideoWidget(
            participantName: _participantData["name"] as String,
            participantAvatar: _participantData["avatar"] as String,
            isVideoEnabled: _isRemoteVideoEnabled,
            isSpeaking: _isRemoteSpeaking,
            onTap: _openUserProfile,
            remoteStream: _remoteStream,
          ),

          // Video overlay with translation and status
          VideoOverlayWidget(
            isControlsVisible: _isControlsVisible,
            onToggleControls: _toggleControls,
            onSwitchCamera: _switchCamera,
            originalText: _currentTranscription,
            translatedText: _currentTranslation,
          ),

          // Picture-in-picture local video
          PipVideoWidget(
            isVisible: _isCameraOn,
            localStream: _localStream,
            onSwitchCamera: _switchCamera,
          ),

          // Call controls
          CallControlsWidget(
            isVisible: _isControlsVisible,
            isMuted: _isMuted,
            isCameraOn: _isCameraOn,
            isSpeakerOn: _isSpeakerOn,
            onToggleMute: _toggleMute,
            onToggleCamera: _toggleCamera,
            onToggleSpeaker: _toggleSpeaker,
            onLanguageSettings: _openLanguageSettings,
            onEndCall: _endCall,
          ),

          // Emergency end call gesture detector
          Positioned.fill(
            child: GestureDetector(
              onLongPress: () {
                HapticFeedback.heavyImpact();
                _showEndCallDialog();
              },
            ),
          ),
        ],
      ),
    );
  }
}
