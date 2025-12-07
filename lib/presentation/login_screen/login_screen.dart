import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import './widgets/app_logo_widget.dart';
import './widgets/login_form_widget.dart';
import './widgets/signup_link_widget.dart';
import './widgets/social_login_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final SupabaseService _supabaseService = SupabaseService.instance;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  void _checkAuthState() {
    // Listen to auth state changes
    _supabaseService.authStateChanges?.listen((data) {
      if (mounted) {
        _navigateBasedOnProfile();
      }
    });

    // Check if user is already signed in
    final currentUser = _supabaseService.currentUser;
    if (currentUser != null) {
      _navigateBasedOnProfile();
    }
  }

  Future<void> _navigateBasedOnProfile() async {
    try {
      // TEST MODE: Skip Supabase check, go directly to home
      debugPrint('🧪 TEST MODE: Skipping Supabase profile check');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home-dashboard');
      }
      return;

      /* ORIGINAL CODE - Commented out for testing
      final currentUser = _supabaseService.currentUser;
      if (currentUser == null) {
        debugPrint('⚠️ No current user found after login');
        return;
      }

      debugPrint('✅ Current user found: ${currentUser.id}');

      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        debugPrint('⚠️ Supabase not initialized, navigating to home anyway');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home-dashboard');
        }
        return;
      }

      // Check if user has a complete profile
      try {
        final profile = await _supabaseService.getUserProfile(currentUser.id);
        debugPrint('📋 Profile data: $profile');

        if (mounted) {
          if (profile != null &&
              profile['full_name'] != null &&
              profile['username'] != null) {
            // Profile exists, go to home
            debugPrint('✅ Profile complete, navigating to home');
            Navigator.pushReplacementNamed(context, '/home-dashboard');
          } else {
            // Profile incomplete, go to profile creation
            debugPrint('⚠️ Profile incomplete, navigating to profile creation');
            Navigator.pushReplacementNamed(context, '/profile-creation');
          }
        }
      } catch (profileError) {
        // If profile fetch fails, assume profile doesn't exist
        debugPrint('⚠️ Profile fetch error: $profileError');
        if (mounted) {
          debugPrint('✅ Navigating to profile creation (profile fetch failed)');
          Navigator.pushReplacementNamed(context, '/profile-creation');
        }
      }
      */
    } catch (e) {
      // If there's an error, try to navigate to home anyway
      debugPrint('❌ Error in _navigateBasedOnProfile: $e');
      if (mounted) {
        // Try to navigate to home as fallback
        try {
          Navigator.pushReplacementNamed(context, '/home-dashboard');
        } catch (navError) {
          debugPrint('❌ Navigation error: $navError');
        }
      }
    }
  }

  Future<void> _handleLogin(String email, String password) async {
    // 🧪 TEST MODE: Skip Supabase, go directly to home
    debugPrint('🧪 TEST MODE: Bypassing login, going to home dashboard');
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home-dashboard');
    }
    return;

    /* ORIGINAL CODE - Uncomment when ready to use Supabase
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Check if Supabase is initialized
      debugPrint('🔍 Checking Supabase initialization...');
      debugPrint('   isInitialized: ${_supabaseService.isInitialized}');
      debugPrint(
          '   client: ${_supabaseService.client != null ? "exists" : "null"}');

      if (!_supabaseService.isInitialized) {
        debugPrint('⚠️ Supabase not initialized! Attempting to initialize...');
        try {
          await _supabaseService.initialize();
          debugPrint(
              '   After initialize attempt, isInitialized: ${_supabaseService.isInitialized}');
        } catch (initError) {
          debugPrint('❌ Failed to initialize Supabase: $initError');
          throw Exception(
              'Supabase not configured. Please check your connection.');
        }
      }

      if (!_supabaseService.isInitialized) {
        throw Exception(
            'Supabase initialization failed. Please restart the app.');
      }

      debugPrint('✅ Supabase is initialized, attempting login...');
      debugPrint('   Email: $email');

      final response = await _supabaseService.signIn(email, password);

      // Check if authentication was successful
      if (response.user == null) {
        throw Exception('Authentication failed: No user returned');
      }

      // Authentication successful, navigate immediately
      debugPrint('✅ Login successful for user: ${response.user!.email}');

      // Wait a bit for auth state to update
      await Future.delayed(const Duration(milliseconds: 300));

      // Navigate based on profile
      await _navigateBasedOnProfile();
    } on AuthException catch (e) {
      // Handle Supabase-specific auth errors
      String userFriendlyMessage;

      switch (e.statusCode) {
        case '400':
          // Check if it's email confirmation error
          if (e.message.toLowerCase().contains('email not confirmed') ||
              e.message.toLowerCase().contains('not confirmed')) {
            userFriendlyMessage =
                'Email not confirmed. For development, please disable email confirmation in Supabase Dashboard > Authentication > Settings.';
          } else {
            userFriendlyMessage =
                'Invalid email or password. Please check your credentials.';
          }
          break;
        case '401':
          userFriendlyMessage = 'Invalid login credentials. Please try again.';
          break;
        case '422':
          userFriendlyMessage =
              'Email not confirmed. Please disable email confirmation in Supabase Dashboard.';
          break;
        case '429':
          userFriendlyMessage =
              'Too many login attempts. Please try again later.';
          break;
        default:
          userFriendlyMessage = 'Login failed: ${e.message}';
      }

      debugPrint('Auth error: ${e.statusCode} - ${e.message}');

      setState(() {
        _errorMessage = userFriendlyMessage;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userFriendlyMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      // Handle other errors
      final errorMsg = '❌ Login error: ${e.toString()}';
      debugPrint(errorMsg);
      debugPrint('   Error type: ${e.runtimeType}');
      if (e is Exception) {
        debugPrint('   Exception message: ${e.toString()}');
      }

      String userFriendlyMessage;
      if (e.toString().contains('Supabase not initialized') ||
          e.toString().contains('Supabase initialization failed')) {
        userFriendlyMessage =
            'Database connection failed. Please restart the app.';
      } else if (e.toString().contains('Supabase client not initialized')) {
        userFriendlyMessage = 'Database not ready. Please restart the app.';
      } else {
        userFriendlyMessage = 'Unable to login: ${e.toString()}';
      }

      setState(() {
        _errorMessage = userFriendlyMessage;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userFriendlyMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
    */
  }

  Future<void> _handleGoogleLogin() async {
    // Add Google login handler
  }

  Future<void> _handleAppleLogin() async {
    // Add Apple login handler
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              AppTheme.lightTheme.scaffoldBackgroundColor,
              AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.05),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 6.h),

                // App Logo
                AppLogoWidget(),

                SizedBox(height: 5.h),

                // Welcome Text with modern styling
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.lightTheme.primaryColor
                          .withValues(alpha: 0.2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Welcome to Callalo',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.lightTheme.primaryColor,
                              letterSpacing: -0.5,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Connect with people worldwide through real-time translation',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Error Message Display
                if (_errorMessage != null) ...[
                  SizedBox(height: 3.h),
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.red.shade200, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(1.5.w),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.error_outline,
                              color: Colors.red.shade700, size: 5.w),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.red.shade900,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 5.h),

                // Login Form
                LoginFormWidget(
                  onLogin: _handleLogin,
                  isLoading: _isLoading,
                ),

                SizedBox(height: 4.h),

                // Social Login Options
                SocialLoginWidget(
                  isLoading: _isLoading,
                  onGoogleLogin: _handleGoogleLogin,
                  onAppleLogin: _handleAppleLogin,
                ),

                SizedBox(height: 4.h),

                // Sign Up Link
                SignupLinkWidget(isLoading: _isLoading),

                SizedBox(height: 4.h),

                // Demo Credentials Section
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                        AppTheme.lightTheme.colorScheme.tertiary
                            .withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.lightTheme.primaryColor
                          .withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.lightTheme.primaryColor,
                            size: 5.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Demo Credentials',
                            style: Theme.of(
                              context,
                            ).textTheme.titleSmall?.copyWith(
                                  color: AppTheme.lightTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      _buildDemoCredential(
                        context: context,
                        label: 'Admin User',
                        email: 'alex@callalo.com',
                        password: 'password123',
                      ),
                      _buildDemoCredential(
                        context: context,
                        label: 'Regular User',
                        email: 'maria@callalo.com',
                        password: 'password123',
                      ),
                      _buildDemoCredential(
                        context: context,
                        label: 'Demo User',
                        email: 'test@callalo.com',
                        password: 'demo123',
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 4.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoCredential({
    required BuildContext context,
    required String label,
    required String email,
    required String password,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Email: $email',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              IconButton(
                onPressed: () {
                  // Copy email to clipboard functionality could be added here
                },
                icon: Icon(
                  Icons.copy,
                  size: 4.w,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Password: $password',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              IconButton(
                onPressed: () {
                  // Copy password to clipboard functionality could be added here
                },
                icon: Icon(
                  Icons.copy,
                  size: 4.w,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
