import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import './widgets/info_collection_widget.dart';
import './widgets/language_selection_widget.dart';
import './widgets/photo_selection_widget.dart';
import './widgets/privacy_preferences_widget.dart';
import './widgets/stepper_indicator_widget.dart';

class ProfileCreation extends StatefulWidget {
  const ProfileCreation({Key? key}) : super(key: key);

  @override
  State<ProfileCreation> createState() => _ProfileCreationState();
}

class _ProfileCreationState extends State<ProfileCreation> {
  final PageController _pageController = PageController();
  final SupabaseService _supabaseService = SupabaseService.instance;
  final ImagePicker _imagePicker = ImagePicker();

  int _currentStep = 0;
  final int _totalSteps = 4;

  // Profile data
  String? _profileImagePath;
  String _fullName = '';
  String _username = '';
  String _bio = '';
  List<Map<String, dynamic>> _selectedLanguages = [];
  String _profileVisibility = 'public';
  bool _isCompleting = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipStep() {
    _nextStep();
  }

  Future<void> _completeProfileCreation() async {
    setState(() => _isCompleting = true);

    try {
      final currentUser = _supabaseService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Upload profile image if selected
      String? profileImageUrl;
      if (_profileImagePath != null) {
        profileImageUrl = await _supabaseService.uploadProfileImage(
          currentUser.id,
          _profileImagePath!,
        );
      }

      // Update user profile
      await _supabaseService.updateUserProfile(currentUser.id, {
        'full_name': _fullName.trim(),
        'username': _username.trim(),
        'bio': _bio.trim().isEmpty ? null : _bio.trim(),
        'profile_visibility': _profileVisibility,
        if (profileImageUrl != null) 'avatar_url': profileImageUrl,
      });

      // Add selected languages
      for (final language in _selectedLanguages) {
        await _supabaseService.addUserLanguage(currentUser.id, language);
      }

      // Update matching preferences
      await _supabaseService.updateMatchingPreferences(currentUser.id, {
        'preferred_languages':
            _selectedLanguages.map((lang) => lang['language_code']).toList(),
        'available_for_matching': true,
      });

      // Show success and navigate to home
      _showSuccessDialog();
    } catch (e) {
      setState(() => _isCompleting = false);
      _showErrorSnackBar('Failed to create profile: $e');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor(true),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, color: Colors.white, size: 10.w),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Welcome to Callalo!',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1.h),
                Text(
                  'Your profile has been created successfully. You can now start connecting with people around the world!',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home-dashboard',
                      (route) => false,
                    );
                  },
                  child: Text('Get Started'),
                ),
              ),
            ],
          ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0: // Photo - optional
        return true;
      case 1: // Info
        return _fullName.trim().isNotEmpty && _username.trim().isNotEmpty;
      case 2: // Languages - optional but recommended
        return true;
      case 3: // Privacy
        return true;
      default:
        return false;
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Add Your Photo';
      case 1:
        return 'Tell Us About You';
      case 2:
        return 'Your Languages';
      case 3:
        return 'Privacy Settings';
      default:
        return 'Create Profile';
    }
  }

  String _getStepSubtitle() {
    switch (_currentStep) {
      case 0:
        return 'Choose a profile picture to help others recognize you';
      case 1:
        return 'Share some basic information about yourself';
      case 2:
        return 'Add languages you speak to find better matches';
      case 3:
        return 'Control who can find and contact you';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading:
            _currentStep > 0
                ? IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: _previousStep,
                )
                : IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
        title: Text(
          'Create Profile',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          if (_currentStep < 3)
            TextButton(
              onPressed: _skipStep,
              child: Text(
                'Skip',
                style: TextStyle(
                  color: AppTheme.lightTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator
            StepperIndicatorWidget(
              currentStep: _currentStep,
              totalSteps: _totalSteps,
            ),

            SizedBox(height: 2.h),

            // Step Title and Subtitle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getStepTitle(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    _getStepSubtitle(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Step Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: NeverScrollableScrollPhysics(),
                children: [
                // Step 1: Photo Selection
                PhotoSelectionWidget(
                  selectedImagePath: _profileImagePath,
                  onImageSelected: (imagePath) {
                    setState(() => _profileImagePath = imagePath);
                  },
                  imagePicker: _imagePicker,
                ),

                // Step 2: Info Collection
                InfoCollectionWidget(
                  fullName: _fullName,
                  username: _username,
                  bio: _bio,
                  onFullNameChanged:
                      (value) => setState(() => _fullName = value),
                  onUsernameChanged:
                      (value) => setState(() => _username = value),
                  onBioChanged: (value) => setState(() => _bio = value),
                ),

                // Step 3: Language Selection
                LanguageSelectionWidget(
                  selectedLanguages: _selectedLanguages,
                  onLanguagesChanged: (languages) {
                    setState(() => _selectedLanguages = languages);
                  },
                ),

                // Step 4: Privacy Preferences
                PrivacyPreferencesWidget(
                  selectedVisibility: _profileVisibility,
                  onVisibilityChanged: (visibility) {
                    setState(() => _profileVisibility = visibility);
                  },
                ),
              ],
            ),
          ),

            // Bottom Navigation
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.shadowLight,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _canProceed()
                          ? (_currentStep < _totalSteps - 1
                              ? _nextStep
                              : _completeProfileCreation)
                          : null,
                  child:
                      _isCompleting
                          ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 5.w,
                                height: 5.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.lightTheme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Text('Creating Profile...'),
                            ],
                          )
                          : Text(
                            _currentStep < _totalSteps - 1
                                ? 'Continue'
                                : 'Complete Profile',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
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
