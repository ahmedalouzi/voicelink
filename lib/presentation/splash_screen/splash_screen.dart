import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _taglineController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _taglineFadeAnimation;

  bool _isInitializing = true;
  String _initializationStatus = 'Initializing services...';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startInitialization();
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _taglineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    _taglineFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeIn,
    ));

    _logoController.forward();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _taglineController.forward();
      }
    });
  }

  Future<void> _startInitialization() async {
    try {
      // Step 1: WebRTC services initialization
      await _updateProgress(0.2, 'Initializing WebRTC services...');
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 2: Socket.io connection setup
      await _updateProgress(0.4, 'Connecting to signaling server...');
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 3: Speech recognition setup
      await _updateProgress(0.6, 'Preparing speech recognition...');
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 4: Translation engine cache
      await _updateProgress(0.8, 'Loading translation engine...');
      await Future.delayed(const Duration(milliseconds: 400));

      // Step 5: Final setup
      await _updateProgress(1.0, 'Ready to connect!');
      await Future.delayed(const Duration(milliseconds: 300));

      // Navigation logic
      await _navigateToNextScreen();
    } catch (e) {
      _handleInitializationError();
    }
  }

  Future<void> _updateProgress(double progress, String status) async {
    if (mounted) {
      setState(() {
        _progress = progress;
        _initializationStatus = status;
      });
    }
  }

  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    // Simulate authentication check
    final bool isAuthenticated = await _checkAuthenticationStatus();
    final bool hasCompletedOnboarding = await _checkOnboardingStatus();

    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      if (isAuthenticated) {
        Navigator.pushReplacementNamed(context, '/home-dashboard');
      } else if (hasCompletedOnboarding) {
        Navigator.pushReplacementNamed(context, '/login-screen');
      } else {
        // For now, navigate to login as onboarding is not in scope
        Navigator.pushReplacementNamed(context, '/login-screen');
      }
    }
  }

  Future<bool> _checkAuthenticationStatus() async {
    // Simulate checking stored authentication token
    await Future.delayed(const Duration(milliseconds: 200));
    return false; // Default to not authenticated for demo
  }

  Future<bool> _checkOnboardingStatus() async {
    // Simulate checking if user has completed onboarding
    await Future.delayed(const Duration(milliseconds: 100));
    return true; // Default to completed for demo
  }

  void _handleInitializationError() {
    if (mounted) {
      setState(() {
        _isInitializing = false;
        _initializationStatus = 'Connection failed. Tap to retry.';
      });
    }
  }

  void _retryInitialization() {
    setState(() {
      _isInitializing = true;
      _progress = 0.0;
      _initializationStatus = 'Retrying initialization...';
    });
    _startInitialization();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppTheme.lightTheme.primaryColor,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.lightTheme.primaryColor,
                AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8),
                AppTheme.lightTheme.colorScheme.tertiary,
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo Animation
                      AnimatedBuilder(
                        animation: _logoController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _logoScaleAnimation.value,
                            child: Opacity(
                              opacity: _logoFadeAnimation.value,
                              child: Container(
                                width: 25.w,
                                height: 25.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4.w),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomIconWidget(
                                      iconName: 'video_call',
                                      size: 8.w,
                                      color: AppTheme.lightTheme.primaryColor,
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      'VL',
                                      style: AppTheme
                                          .lightTheme.textTheme.titleLarge
                                          ?.copyWith(
                                        color: AppTheme.lightTheme.primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 6.w,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 4.h),

                      // App Name
                      AnimatedBuilder(
                        animation: _logoController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _logoFadeAnimation.value,
                            child: Text(
                              'Callalo',
                              style: AppTheme.lightTheme.textTheme.headlineLarge
                                  ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 8.w,
                                letterSpacing: 1.2,
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 2.h),

                      // Tagline
                      AnimatedBuilder(
                        animation: _taglineController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _taglineFadeAnimation.value,
                            child: Text(
                              'Breaking Language Barriers',
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 4.w,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Loading Section
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isInitializing) ...[
                        // Progress Indicator
                        Container(
                          width: 60.w,
                          height: 0.8.h,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(1.h),
                          ),
                          child: Stack(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 60.w * _progress,
                                height: 0.8.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(1.h),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 3.h),

                        // Status Text
                        Text(
                          _initializationStatus,
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 3.5.w,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 2.h),

                        // Loading Dots Animation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (index) {
                            return AnimatedContainer(
                              duration:
                                  Duration(milliseconds: 600 + (index * 200)),
                              margin: EdgeInsets.symmetric(horizontal: 1.w),
                              width: 2.w,
                              height: 2.w,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.6),
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                        ),
                      ] else ...[
                        // Retry Button
                        GestureDetector(
                          onTap: _retryInitialization,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3.w),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomIconWidget(
                                  iconName: 'refresh',
                                  size: 5.w,
                                  color: AppTheme.lightTheme.primaryColor,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Retry',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleMedium
                                      ?.copyWith(
                                    color: AppTheme.lightTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 2.h),

                        Text(
                          _initializationStatus,
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 3.5.w,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),

                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
