import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/account_section_widget.dart';
import './widgets/advanced_settings_widget.dart';
import './widgets/data_management_widget.dart';
import './widgets/language_preferences_widget.dart';
import './widgets/notification_preferences_widget.dart';
import './widgets/privacy_section_widget.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({Key? key}) : super(key: key);

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  // Mock user data
  final Map<String, dynamic> _userProfile = {
    "displayName": "Alex Johnson",
    "username": "alex_translator",
    "email": "alex@callalo.com",
    "phone": "+1 (234) 567-8900",
    "isPhoneVerified": true,
    "isEmailVerified": true,
    "avatar":
        "https://images.unsplash.com/photo-1523893759231-add5de21db0f",
    "semanticLabel":
        "Professional headshot of a young person with short brown hair wearing a casual blue shirt",
  };

  // Settings state
  Map<String, bool> _privacySettings = {
    "publicDiscovery": true,
    "contactOnlyMode": false,
    "invisibleStatus": false,
  };

  Map<String, bool> _notificationSettings = {
    "followerRequests": true,
    "languagePartnerSuggestions": true,
    "profileViews": false,
  };

  Map<String, bool> _socialSettings = {
    "activitySharing": true,
    "achievementDisplay": true,
    "callStatisticsVisibility": true,
  };

  List<Map<String, dynamic>> _languages = [
    {"name": "English", "proficiency": "Native", "isTranslation": true},
    {"name": "Spanish", "proficiency": "Fluent", "isTranslation": true},
    {"name": "French", "proficiency": "Intermediate", "isTranslation": false},
    {"name": "Mandarin", "proficiency": "Beginner", "isTranslation": false},
  ];

  bool _hasUnsavedChanges = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (!didPop && _hasUnsavedChanges) {
          final shouldPop = await _showUnsavedChangesDialog();
          if (shouldPop && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.lightTheme.colorScheme.surface,
          elevation: 0,
          leading: IconButton(
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () async {
              if (_hasUnsavedChanges) {
                if (await _showUnsavedChangesDialog()) {
                  Navigator.pop(context);
                }
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            'Profile Settings',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          actions: [
            if (_hasUnsavedChanges)
              TextButton(
                onPressed: _saveChanges,
                child: Text(
                  'Save',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 2.h),

              // Account Information Section
              AccountSectionWidget(
                userProfile: _userProfile,
                onProfileUpdated: (updatedProfile) {
                  setState(() {
                    _userProfile.addAll(updatedProfile);
                    _hasUnsavedChanges = true;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Privacy & Visibility Section
              PrivacySectionWidget(
                privacySettings: _privacySettings,
                onSettingsChanged: (settings) {
                  setState(() {
                    _privacySettings = settings;
                    _hasUnsavedChanges = true;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Language Preferences Section
              LanguagePreferencesWidget(
                languages: _languages,
                onLanguagesChanged: (languages) {
                  setState(() {
                    _languages = languages;
                    _hasUnsavedChanges = true;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Notification Preferences Section
              NotificationPreferencesWidget(
                notificationSettings: _notificationSettings,
                socialSettings: _socialSettings,
                onNotificationSettingsChanged: (settings) {
                  setState(() {
                    _notificationSettings = settings;
                    _hasUnsavedChanges = true;
                  });
                },
                onSocialSettingsChanged: (settings) {
                  setState(() {
                    _socialSettings = settings;
                    _hasUnsavedChanges = true;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Data Management Section
              DataManagementWidget(
                onDataExported: () {
                  // Handle data export
                  _showSnackBar(
                    'Data export requested. You will receive an email shortly.',
                  );
                },
                onDataDeleted: (dataType) {
                  // Handle selective data deletion
                  _showSnackBar('$dataType data deletion requested.');
                },
              ),

              SizedBox(height: 2.h),

              // Advanced Settings Section
              AdvancedSettingsWidget(
                username: _userProfile['username'] as String,
                onUsernameChanged: (newUsername) {
                  setState(() {
                    _userProfile['username'] = newUsername;
                    _hasUnsavedChanges = true;
                  });
                },
                onAccountDeactivated: () {
                  _showDeactivationDialog();
                },
              ),

              SizedBox(height: 4.h),

              // Help & Support
              _buildHelpSection(),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Help & Support',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 2.h),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'help',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            title: Text('Help Center'),
            trailing: CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
            onTap: () {
              // Navigate to help center
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'support',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            title: Text('Contact Support'),
            trailing: CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
            onTap: () {
              // Contact support
            },
          ),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'feedback',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            title: Text('Send Feedback'),
            trailing: CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
            onTap: () {
              // Send feedback
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveChanges() async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: CircularProgressIndicator(
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
    );

    // Simulate API call
    await Future.delayed(Duration(seconds: 2));

    Navigator.pop(context); // Close loading dialog

    setState(() {
      _hasUnsavedChanges = false;
    });

    _showSnackBar('Settings saved successfully!');
  }

  Future<bool> _showUnsavedChangesDialog() async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text('Unsaved Changes'),
                content: Text(
                  'You have unsaved changes. Do you want to discard them?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text('Discard', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
        ) ??
        false;
  }

  void _showDeactivationDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Deactivate Account'),
            content: Text(
              'Are you sure you want to deactivate your account? This action can be reversed within 30 days.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Handle account deactivation
                  _showSnackBar('Account deactivation requested.');
                },
                child: Text('Deactivate', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
