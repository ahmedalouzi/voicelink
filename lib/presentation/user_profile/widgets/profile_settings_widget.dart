import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ProfileSettingsWidget extends StatelessWidget {
  final Map<String, dynamic> profile;
  final Function(String) onVisibilityChange;

  const ProfileSettingsWidget({
    Key? key,
    required this.profile,
    required this.onVisibilityChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.settings_outlined,
                color: AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Privacy Settings',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Profile Visibility Setting
          _buildVisibilitySection(context),

          SizedBox(height: 3.h),

          // Quick Settings Toggles
          _buildQuickToggles(context),
        ],
      ),
    );
  }

  Widget _buildVisibilitySection(BuildContext context) {
    final currentVisibility = profile['profile_visibility'] ?? 'public';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Who can find your profile',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 1.h),
        Text(
          'Control who can discover and view your profile',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
        ),
        SizedBox(height: 2.h),
        _buildVisibilityOption(
          context: context,
          value: 'public',
          title: 'Public',
          subtitle: 'Anyone can find and view your profile',
          icon: Icons.public,
          isSelected: currentVisibility == 'public',
        ),
        SizedBox(height: 1.h),
        _buildVisibilityOption(
          context: context,
          value: 'contacts_only',
          title: 'Contacts Only',
          subtitle: 'Only people you\'ve called can find you',
          icon: Icons.people_outline,
          isSelected: currentVisibility == 'contacts_only',
        ),
        SizedBox(height: 1.h),
        _buildVisibilityOption(
          context: context,
          value: 'private',
          title: 'Private',
          subtitle: 'Hidden from search and discovery',
          icon: Icons.visibility_off_outlined,
          isSelected: currentVisibility == 'private',
        ),
      ],
    );
  }

  Widget _buildVisibilityOption({
    required BuildContext context,
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onVisibilityChange(value),
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.primaryColor.withAlpha(26)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withAlpha(51),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 5.w,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppTheme.lightTheme.primaryColor
                              : null,
                        ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickToggles(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Settings',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 2.h),
        _buildToggleItem(
          context: context,
          title: 'Available for calls',
          subtitle: 'Show as available for random matching',
          icon: Icons.call_outlined,
          value: true, // Get from matching preferences
          onChanged: (value) {
            // Update matching availability
          },
        ),
        SizedBox(height: 1.h),
        _buildToggleItem(
          context: context,
          title: 'Show online status',
          subtitle: 'Let others see when you\'re online',
          icon: Icons.online_prediction_outlined,
          value: profile['is_online'] ?? false,
          onChanged: (value) {
            // Update online status visibility
          },
        ),
        SizedBox(height: 1.h),
        _buildToggleItem(
          context: context,
          title: 'Profile notifications',
          subtitle: 'Get notified about profile views',
          icon: Icons.notifications_outlined,
          value: false, // Get from user preferences
          onChanged: (value) {
            // Update notification preferences
          },
        ),
      ],
    );
  }

  Widget _buildToggleItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.w),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppTheme.lightTheme.primaryColor,
              size: 5.w,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.lightTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}
