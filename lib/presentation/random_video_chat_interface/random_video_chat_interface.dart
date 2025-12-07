import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';

import '../../core/app_export.dart';
import '../../services/stt_service.dart';
import '../../services/translation_service.dart';
import '../../services/tts_service.dart';
import '../../services/audio_capture_service.dart';
import '../../services/language_preferences_service.dart';
import '../../services/webrtc_service.dart';
import '../../services/signaling_service.dart';
import '../../services/friends_service.dart';
import './widgets/control_panel_widget.dart';
import './widgets/swipe_instructions_widget.dart';
import './widgets/match_counter_widget.dart';
import './widgets/filter_controls_widget.dart';
import './widgets/video_chat_bottom_nav_widget.dart';

class RandomVideoChatInterface extends StatefulWidget {
  const RandomVideoChatInterface({Key? key}) : super(key: key);

  @override
  State<RandomVideoChatInterface> createState() =>
      _RandomVideoChatInterfaceState();
}

class _RandomVideoChatInterfaceState extends State<RandomVideoChatInterface>
    with TickerProviderStateMixin {
  bool _isVideoOn = true;
  bool _isFrontCamera = true;
  bool _isSearching = false;
  bool _isConnected = true;
  bool _isTranslationActive = false;
  int _currentBottomNavIndex = 0;
  int _matchCount = 422370;
  String _selectedGender = 'All';
  String _selectedCountry = 'All';
  
  // Translation services
  final STTService _sttService = STTService();
  final TranslationService _translationService = TranslationService();
  final TTSService _ttsService = TTSService();
  final AudioCaptureService _audioCaptureService = AudioCaptureService();
  final LanguagePreferencesService _languagePrefs = LanguagePreferencesService();
  final WebRTCService _webrtcService = WebRTCService();
  final SignalingService _signalingService = SignalingService();
  final FriendsService _friendsService = FriendsService();
  late final AudioPlayer _ttsPlayer;
  
  // WebRTC for sending TTS audio to remote peer
  String? _roomId;
  String? _userId;
  String? _currentMatchedUserId;
  String? _currentMatchedSocketId;
  bool _isFriend = false;
  
  // Language settings
  String _sourceLanguage = 'es'; // User's language (Spanish)
  String _targetLanguage = 'en'; // Partner's language (English)
  
  // Translation UI - Removed (no text display, only audio)

  // Mock data for random participants
  final List<Map<String, dynamic>> _participants = [
    {
      "id": 1,
      "avatar":
          "https://images.unsplash.com/photo-1604979093905-73791e4f75f5",
      "semanticLabel":
          "Young woman with long brown hair smiling outdoors in sunlight",
      "country": "USA",
      "gender": "Female",
    },
    {
      "id": 2,
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_1c29114c3-1763296583827.png",
      "semanticLabel": "Bearded man in casual shirt with confident expression",
      "country": "UK",
      "gender": "Male",
    },
    {
      "id": 3,
      "avatar": "https://images.unsplash.com/photo-1704551409837-825fceb29f08",
      "semanticLabel":
          "Asian woman with black hair wearing white top looking at camera",
      "country": "Japan",
      "gender": "Female",
    },
    {
      "id": 4,
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_1d09b35e1-1763296580927.png",
      "semanticLabel":
          "Smiling African American man with short hair in casual wear",
      "country": "USA",
      "gender": "Male",
    },
    {
      "id": 5,
      "avatar":
          "https://images.unsplash.com/photo-1608228435980-91a0c2760f92",
      "semanticLabel":
          "Hispanic woman with wavy hair in colorful scarf outdoors",
      "country": "Spain",
      "gender": "Female",
    },
  ];

  int _currentParticipantIndex = 0;
  late AnimationController _swipeController;
  late AnimationController _searchingController;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchingController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _currentParticipantIndex = math.Random().nextInt(_participants.length);
    _ttsPlayer = AudioPlayer();
    _loadLanguagePreferences();
    
    // Initialize WebRTC for random matching
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWebRTC();
    });
  }
  
  Future<void> _loadLanguagePreferences() async {
    try {
      final languages = await _languagePrefs.getLanguages();
      setState(() {
        _sourceLanguage = languages['source'] ?? 'es';
        _targetLanguage = languages['target'] ?? 'en';
      });
    } catch (e) {
      debugPrint('Error loading language preferences: $e');
    }
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _searchingController.dispose();
    _audioCaptureService.stopCapture();
    _sttService.dispose();
    _translationService.dispose();
    _ttsService.dispose();
    _ttsPlayer.dispose();
    super.dispose();
  }
  
  void _handleTranslationToggle() {
    if (_isTranslationActive) {
      // Stop translation
      _stopTranslation();
    } else {
      // Start translation - show language settings dialog
      _showLanguageSettingsDialog();
    }
  }
  
  void _showLanguageSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Translation Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Your Language (Source):'),
            DropdownButton<String>(
              value: _sourceLanguage,
              items: ['es', 'en', 'fr', 'de', 'it', 'pt', 'ru', 'ja', 'ko', 'zh']
                  .map((lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(_getLanguageName(lang)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _sourceLanguage = value;
                  });
                }
              },
            ),
            SizedBox(height: 2.h),
            Text('Partner\'s Language (Target):'),
            DropdownButton<String>(
              value: _targetLanguage,
              items: ['es', 'en', 'fr', 'de', 'it', 'pt', 'ru', 'ja', 'ko', 'zh']
                  .map((lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(_getLanguageName(lang)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _targetLanguage = value;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startTranslation();
            },
            child: Text('Start Translation'),
          ),
        ],
      ),
    );
  }
  
  String _getLanguageName(String code) {
    const names = {
      'es': 'Spanish',
      'en': 'English',
      'fr': 'French',
      'de': 'German',
      'it': 'Italian',
      'pt': 'Portuguese',
      'ru': 'Russian',
      'ja': 'Japanese',
      'ko': 'Korean',
      'zh': 'Chinese',
    };
    return names[code] ?? code;
  }
  
  Future<void> _startTranslation() async {
    try {
      setState(() {
        _isTranslationActive = true;
      });
      
      // Generate user ID and room ID for translation services
      final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';
      final roomId = 'room-${DateTime.now().millisecondsSinceEpoch}';
      
      // Initialize STT
      await _sttService.initialize(
        baseUrl: AppConfig.sttServerUrl,
        userId: userId,
        roomId: roomId,
        language: _sourceLanguage,
      );
      
      // Initialize Translation
      await _translationService.initialize(
        baseUrl: AppConfig.translationServerUrl,
        userId: userId,
        roomId: roomId,
      );
      
      // Initialize TTS
      await _ttsService.initialize(
        baseUrl: AppConfig.ttsServerUrl,
        userId: userId,
        roomId: roomId,
      );
      
      // Set up STT callback - No text display, only audio translation
      _sttService.onTranscription = (text) {
        // Don't show text, just translate silently
        if (text.isNotEmpty) {
          _translationService.translate(
            text: text,
            sourceLanguage: _sourceLanguage,
            targetLanguage: _targetLanguage,
          );
        }
      };
      
      // Set up Translation callback - Generate TTS audio only (no text display)
      _translationService.onTranslation = (originalText, translatedText) {
        // Generate TTS audio for translated text - partner will hear this
        if (translatedText.isNotEmpty) {
          _ttsService.generateAudio(
            text: translatedText,
            language: _targetLanguage,
          );
        }
      };
      
      // Set up TTS callback - Play locally AND send to remote peer via WebRTC
      _ttsService.onAudioGenerated = (audioBytes, text) {
        // Play TTS audio locally (optional - you can disable this)
        // _playTTSAudio(audioBytes);
        
        // Send TTS audio to remote peer via WebRTC (so partner hears translated speech)
        _sendTTSAudioToRemote(audioBytes);
      };
      
      // Start audio capture
      await _audioCaptureService.startCapture(
        onData: (audioData) {
          _sttService.sendAudioChunk(audioData);
        },
      );
      
      debugPrint('Translation started: $_sourceLanguage → $_targetLanguage');
    } catch (e) {
      debugPrint('Error starting translation: $e');
      setState(() {
        _isTranslationActive = false;
      });
    }
  }
  
  void _stopTranslation() {
    _audioCaptureService.stopCapture();
    _sttService.dispose();
    _translationService.dispose();
    _ttsService.dispose();
    setState(() {
      _isTranslationActive = false;
    });
  }
  
  /// Send TTS audio to remote peer via WebRTC
  /// This enables the remote user to hear the translated speech
  Future<void> _sendTTSAudioToRemote(Uint8List audioBytes) async {
    try {
      if (!_webrtcService.isCallActive || _roomId == null) {
        debugPrint('Cannot send TTS audio: Call not active or room not set');
        return;
      }

      // Add TTS audio track to peer connection for remote transmission
      await _webrtcService.addTTSAudioTrack(audioBytes);

      debugPrint('TTS audio sent to remote peer (${audioBytes.length} bytes)');
    } catch (e) {
      debugPrint('Error sending TTS audio to remote: $e');
    }
  }
  
  /// Initialize WebRTC connection for random matching
  Future<void> _initializeWebRTC() async {
    try {
      // Initialize WebRTC
      await _webrtcService.initialize();
      
      // Initialize signaling
      await _signalingService.initialize(
        baseUrl: AppConfig.signalingServerUrl,
      );
      
      // Generate user ID and room ID
      _userId = 'user-${DateTime.now().millisecondsSinceEpoch}';
      _roomId = 'match-${DateTime.now().millisecondsSinceEpoch}';
      
      // Start matching
      await _signalingService.startMatching(_userId!);
      
      // Listen for match
      _signalingService.onMatched = (roomId, userId, matchedUserId, matchedSocketId) {
        setState(() {
          _roomId = roomId;
          _currentMatchedUserId = matchedUserId;
          _currentMatchedSocketId = matchedSocketId;
          _isConnected = true;
          _isSearching = false;
          _isFriend = false; // Reset friend status for new match
        });
        
        // Check friendship status
        _checkFriendshipStatus();
        
        // Join room and start WebRTC
        _signalingService.joinRoom(roomId, _userId!);
        _startWebRTCCall();
      };
      
      setState(() {
        _isSearching = true;
      });
    } catch (e) {
      debugPrint('Error initializing WebRTC: $e');
    }
  }
  
  Future<void> _startWebRTCCall() async {
    try {
      // Get user media
      await _webrtcService.getUserMedia(
        audio: true,
        video: _isVideoOn,
        facingMode: _isFrontCamera,
      );
      
      // Create offer
      final offer = await _webrtcService.createOffer();
      await _signalingService.sendOffer(offer);
    } catch (e) {
      debugPrint('Error starting WebRTC call: $e');
    }
  }

  void _handleVideoToggle() {
    setState(() {
      _isVideoOn = !_isVideoOn;
    });
  }

  void _handleNextUser() {
    setState(() {
      _isSearching = true;
      _isConnected = false;
    });

    Future.delayed(Duration(milliseconds: 1500), () {
      setState(() {
        _currentParticipantIndex =
            (_currentParticipantIndex + 1) % _participants.length;
        _isSearching = false;
        _isConnected = true;
        _matchCount += math.Random().nextInt(10) + 1;
      });
    });
  }

  void _handleCameraSwitch() {
    setState(() {
      _isFrontCamera = !_isFrontCamera;
    });
  }

  void _handleMessageTap() {
    _showChatOverlay();
  }

  Future<void> _checkFriendshipStatus() async {
    if (_currentMatchedUserId == null) return;
    
    try {
      final status = await _friendsService.checkFriendshipStatus(_currentMatchedUserId!);
      setState(() {
        _isFriend = status == 'accepted';
      });
    } catch (e) {
      debugPrint('Error checking friendship status: $e');
    }
  }

  Future<void> _handleAddFriend() async {
    if (_currentMatchedUserId == null) return;

    try {
      // Check if already friends
      final status = await _friendsService.checkFriendshipStatus(_currentMatchedUserId!);
      
      if (status == 'accepted') {
        // Already friends
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Already friends!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      if (status == 'pending') {
        // Request already sent
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Friend request already sent!'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Send friend request
      await _friendsService.sendFriendRequest(_currentMatchedUserId!);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Friend request sent!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        setState(() {
          _isFriend = true;
        });
      }
    } catch (e) {
      debugPrint('Error adding friend: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add friend: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleViewProfile() async {
    if (_currentMatchedUserId == null) return;

    try {
      // Navigate to friend profile (with reels)
      Navigator.pushNamed(
        context,
        '/luxurious-friend-profile',
        arguments: {
          'friendId': _currentMatchedUserId!,
        },
      );
    } catch (e) {
      debugPrint('Error viewing profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to view profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showChatOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: 60.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.lightTheme.colorScheme.outline,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chat',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: CustomIconWidget(
                          iconName: 'close',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Start a conversation',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: AppTheme.lightTheme.colorScheme.outline,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.5.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: CustomIconWidget(
                            iconName: 'send',
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _handleGenderFilter(String gender) {
    setState(() {
      _selectedGender = gender;
    });
    _handleNextUser();
  }

  void _handleCountryFilter(String country) {
    setState(() {
      _selectedCountry = country;
    });
    _handleNextUser();
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        // Already on Video Chat
        break;
      case 1:
        // Navigate to Live (not implemented)
        break;
      case 2:
        // Navigate to Lounge (not implemented)
        break;
      case 3:
        // Navigate to History
        Navigator.pushNamed(context, '/home-dashboard');
        break;
      case 4:
        // Navigate to Message (not implemented)
        break;
    }
  }

  void _handleHorizontalDrag(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragOffset.abs() > 100) {
      if (_dragOffset > 0) {
        // Swipe right - continue conversation
        _swipeController.forward().then((_) {
          _swipeController.reset();
          setState(() {
            _dragOffset = 0.0;
          });
        });
      } else {
        // Swipe left - next user
        _swipeController.forward().then((_) {
          _swipeController.reset();
          _handleNextUser();
          setState(() {
            _dragOffset = 0.0;
          });
        });
      }
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentParticipant = _participants[_currentParticipantIndex];

    return Scaffold(
      body: GestureDetector(
        onHorizontalDragUpdate: _handleHorizontalDrag,
        onHorizontalDragEnd: _handleDragEnd,
        child: Stack(
          children: [
            // Remote Video Background (Full Screen)
            Positioned.fill(
              child:
                  _isConnected && !_isSearching
                      ? Transform.translate(
                        offset: Offset(_dragOffset, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(
                                currentParticipant['avatar'] as String,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      )
                      : Container(
                        color: Colors.black87,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RotationTransition(
                                turns: _searchingController,
                                child: CustomIconWidget(
                                  iconName: 'refresh',
                                  color: Colors.white,
                                  size: 48,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Searching for next user...',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
            ),

            // Dark Gradient Overlay for UI Visibility
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(153),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withAlpha(179),
                    ],
                    stops: [0.0, 0.2, 0.7, 1.0],
                  ),
                ),
              ),
            ),

            // Match Counter (Top Center)
            Positioned(
              top: 6.h,
              left: 0,
              right: 0,
              child: MatchCounterWidget(
                matchCount: _matchCount,
                isConnected: _isConnected && !_isSearching,
              ),
            ),

            // Swipe Instructions (Center Right)
            if (_isConnected && !_isSearching)
              Positioned(
                top: 35.h,
                right: 8.w,
                child: SwipeInstructionsWidget(),
              ),

            // Translation overlay removed - only audio translation (no text display)
            
            // Left Control Panel
            Positioned(
              left: 4.w,
              top: 25.h,
              child: ControlPanelWidget(
                isVideoOn: _isVideoOn,
                isFrontCamera: _isFrontCamera,
                isTranslationActive: _isTranslationActive,
                onVideoToggle: _handleVideoToggle,
                onNextUser: _handleNextUser,
                onCameraSwitch: _handleCameraSwitch,
                onMessageTap: _handleMessageTap,
                onTranslationToggle: _handleTranslationToggle,
                onAddFriend: _isConnected && !_isSearching && _currentMatchedUserId != null
                    ? _handleAddFriend
                    : null,
                onViewProfile: _isConnected && !_isSearching && _currentMatchedUserId != null
                    ? _handleViewProfile
                    : null,
              ),
            ),

            // Bottom Filter Controls
            Positioned(
              bottom: 16.h,
              left: 0,
              right: 0,
              child: FilterControlsWidget(
                selectedGender: _selectedGender,
                selectedCountry: _selectedCountry,
                onGenderChange: _handleGenderFilter,
                onCountryChange: _handleCountryFilter,
              ),
            ),

            // Bottom Navigation
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoChatBottomNavWidget(
                currentIndex: _currentBottomNavIndex,
                onTap: _handleBottomNavTap,
              ),
            ),

            // Back Button (Top Left)
            Positioned(
              top: 5.h,
              left: 4.w,
              child: SafeArea(
                child: Container(
                  width: 11.w,
                  height: 11.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(77),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: CustomIconWidget(
                      iconName: 'arrow_back',
                      color: Colors.white,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
