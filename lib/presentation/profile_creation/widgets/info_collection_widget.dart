import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class InfoCollectionWidget extends StatelessWidget {
  final String fullName;
  final String username;
  final String bio;
  final Function(String) onFullNameChanged;
  final Function(String) onUsernameChanged;
  final Function(String) onBioChanged;

  const InfoCollectionWidget({
    Key? key,
    required this.fullName,
    required this.username,
    required this.bio,
    required this.onFullNameChanged,
    required this.onUsernameChanged,
    required this.onBioChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),

          // Full Name Field
          _buildInputSection(
            context: context,
            label: 'Full Name',
            hint: 'Enter your full name',
            value: fullName,
            onChanged: onFullNameChanged,
            required: true,
            icon: Icons.person_outline,
          ),

          SizedBox(height: 3.h),

          // Username Field
          _buildInputSection(
            context: context,
            label: 'Username',
            hint: 'Choose a unique username',
            value: username,
            onChanged: onUsernameChanged,
            required: true,
            icon: Icons.alternate_email,
            prefix: '@',
            validator: _validateUsername,
          ),

          SizedBox(height: 3.h),

          // Bio Field
          _buildInputSection(
            context: context,
            label: 'Bio (Optional)',
            hint: 'Tell others about yourself...',
            value: bio,
            onChanged: onBioChanged,
            required: false,
            icon: Icons.description_outlined,
            maxLines: 3,
            maxLength: 150,
            helperText:
                'Share your interests, hobbies, or what you love about languages',
          ),

          SizedBox(height: 4.h),

          // Tips Card
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withAlpha(51),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.tips_and_updates_outlined,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 6.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Profile Tips',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildTip(
                  context: context,
                  icon: Icons.verified_user_outlined,
                  title: 'Use your real name',
                  description: 'This helps others trust and recognize you',
                ),
                _buildTip(
                  context: context,
                  icon: Icons.psychology_outlined,
                  title: 'Be authentic',
                  description: 'Share genuine interests in your bio',
                ),
                _buildTip(
                  context: context,
                  icon: Icons.language_outlined,
                  title: 'Mention languages',
                  description: 'Include languages you want to practice',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection({
    required BuildContext context,
    required String label,
    required String hint,
    required String value,
    required Function(String) onChanged,
    required bool required,
    required IconData icon,
    String? prefix,
    String? helperText,
    int maxLines = 1,
    int? maxLength,
    String? Function(String)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (required) ...[
              SizedBox(width: 1.w),
              Text(
                '*',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),

        SizedBox(height: 1.h),

        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            prefixText: prefix,
            helperText: helperText,
            helperMaxLines: 2,
            counterText:
                maxLength != null ? '${value.length}/$maxLength' : null,
            errorText: validator != null ? validator(value) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildTip({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.lightTheme.primaryColor, size: 5.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.lightTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.primaryColor.withAlpha(204),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _validateUsername(String username) {
    if (username.isEmpty) return null;

    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (username.length > 20) {
      return 'Username must be less than 20 characters';
    }

    // Check for valid characters (alphanumeric and underscores only)
    final validPattern = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!validPattern.hasMatch(username)) {
      return 'Username can only contain letters, numbers, and underscores';
    }

    // Check if username starts with a letter
    if (!RegExp(r'^[a-zA-Z]').hasMatch(username)) {
      return 'Username must start with a letter';
    }

    return null;
  }
}
