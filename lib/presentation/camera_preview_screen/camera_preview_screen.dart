import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

class CameraPreviewScreen extends StatefulWidget {
  const CameraPreviewScreen({Key? key}) : super(key: key);

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen>
    with TickerProviderStateMixin {
  bool _isVideoOn = true;
  bool _isFrontCamera = true;
  bool _isLoading = true;
  double _dragOffset = 0.0;
  late AnimationController _pulseController;
  late AnimationController _swipeHintController;

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _cameraInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _swipeHintController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _initializeCamera();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _swipeHintController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      bool hasPermission = await _requestCameraPermission();

      if (!hasPermission) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Camera permission denied. Please enable camera access in settings.';
        });
        return;
      }

      // Get available cameras
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No cameras found on this device.';
        });
        return;
      }

      // Select front camera by default (or first available)
      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first);

      // Initialize camera controller
      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      // Apply camera settings
      await _applyCameraSettings();

      if (mounted) {
        setState(() {
          _cameraInitialized = true;
          _isLoading = false;
          _isFrontCamera = camera.lensDirection == CameraLensDirection.front;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to initialize camera: ${e.toString()}';
        });
      }
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) {
      return true; // Browser handles permissions
    }

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _applyCameraSettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);

      // Skip flash settings on web
      if (!kIsWeb) {
        try {
          await _cameraController!.setFlashMode(FlashMode.off);
        } catch (e) {
          // Flash not supported, continue
        }
      }
    } catch (e) {
      // Settings not supported, continue
    }
  }

  void _handleVideoToggle() async {
    if (!_cameraInitialized) return;

    setState(() {
      _isVideoOn = !_isVideoOn;
    });

    if (_isVideoOn) {
      // Reinitialize camera when turning video back on
      await _initializeCamera();
    } else {
      // Pause camera preview
      await _cameraController?.pausePreview();
    }
  }

  void _handleCameraSwitch() async {
    if (!_cameraInitialized || _cameras.length < 2) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Dispose current controller
      await _cameraController?.dispose();

      // Find opposite camera
      final newCamera = _cameras.firstWhere(
        (camera) =>
            camera.lensDirection ==
            (_isFrontCamera
                ? CameraLensDirection.back
                : CameraLensDirection.front),
        orElse: () => _cameras.first,
      );

      // Initialize new camera
      _cameraController = CameraController(
        newCamera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      await _applyCameraSettings();

      if (mounted) {
        setState(() {
          _isFrontCamera = !_isFrontCamera;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to switch camera';
        });
      }
    }
  }

  void _handleHorizontalDrag(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
      if (_dragOffset > 0) _dragOffset = 0; // Prevent right swipe, allow left
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragOffset < -100) {
      // Swipe left detected - navigate to random video chat
      Navigator.pushReplacementNamed(context, '/random-video-chat-interface');
    } else {
      // Reset position
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onHorizontalDragUpdate: _handleHorizontalDrag,
        onHorizontalDragEnd: _handleDragEnd,
        child: Stack(
          children: [
            // Camera Preview Background
            Positioned.fill(
              child: _isLoading
                  ? Container(
                      color: Colors.black87,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 15.w,
                              height: 15.w,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.lightTheme.primaryColor,
                                ),
                                strokeWidth: 3,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Initializing camera...',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _errorMessage != null
                      ? Container(
                          color: Colors.black87,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(6.w),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomIconWidget(
                                    iconName: 'error_outline',
                                    color: Colors.red,
                                    size: 60,
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    'Camera Error',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    _errorMessage!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Colors.white.withAlpha(179),
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 4.h),
                                  ElevatedButton.icon(
                                    onPressed: _initializeCamera,
                                    icon: CustomIconWidget(
                                      iconName: 'refresh',
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    label: Text('Retry'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppTheme.lightTheme.primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 6.w,
                                        vertical: 2.h,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Transform.translate(
                          offset: Offset(_dragOffset, 0),
                          child: _cameraInitialized && _isVideoOn
                              ? CameraPreview(_cameraController!)
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF1A237E),
                                        Color(0xFF0D47A1),
                                        Color(0xFF01579B),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        CustomIconWidget(
                                          iconName: 'videocam_off',
                                          color: Colors.white.withAlpha(179),
                                          size: 80,
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Camera is off',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
            ),

            // Dark Gradient Overlay for UI Visibility
            if (!_isLoading && _errorMessage == null)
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

            // Top Instructions
            if (!_isLoading && _errorMessage == null)
              Positioned(
                top: 8.h,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'Your Camera is Ready',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5.w,
                          vertical: 1.5.h,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppTheme.lightTheme.primaryColor.withAlpha(204),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomIconWidget(
                              iconName: 'info',
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              'Swipe left to start meeting people',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Center Swipe Indicator
            if (!_isLoading && _errorMessage == null)
              Positioned(
                top: 40.h,
                left: 8.w,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset.zero,
                    end: Offset(-0.3, 0),
                  ).animate(_swipeHintController),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(51),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withAlpha(128),
                        width: 2,
                      ),
                    ),
                    child: CustomIconWidget(
                      iconName: 'arrow_back',
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),

            // Left Control Panel
            if (!_isLoading && _errorMessage == null)
              Positioned(
                left: 4.w,
                top: 25.h,
                child: Column(
                  children: [
                    // Video Toggle
                    Container(
                      width: 14.w,
                      height: 14.w,
                      decoration: BoxDecoration(
                        color: _isVideoOn
                            ? AppTheme.lightTheme.primaryColor
                            : Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(77),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: _handleVideoToggle,
                        icon: CustomIconWidget(
                          iconName: _isVideoOn ? 'videocam' : 'videocam_off',
                          color: Colors.white,
                          size: 24,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    // Camera Switch
                    if (_cameras.length > 1)
                      Container(
                        width: 14.w,
                        height: 14.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withAlpha(128),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(77),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: _handleCameraSwitch,
                          icon: CustomIconWidget(
                            iconName: 'cameraswitch',
                            color: Colors.white,
                            size: 24,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                  ],
                ),
              ),

            // Bottom Instructions
            if (!_isLoading && _errorMessage == null)
              Positioned(
                bottom: 10.h,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    FadeTransition(
                      opacity: Tween<double>(begin: 0.5, end: 1.0)
                          .animate(_pulseController),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 10.w),
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(179),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.lightTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomIconWidget(
                              iconName: 'swipe',
                              color: AppTheme.lightTheme.primaryColor,
                              size: 28,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                'Swipe left when you\'re ready to connect',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
