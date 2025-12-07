import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PrivacySectionWidget extends StatelessWidget {
  final Map<String, bool> privacySettings;
  final Function(Map<String, bool>) onSettingsChanged;

  const PrivacySectionWidget({
    Key? key,
    required this.privacySettings,
    required this.onSettingsChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            'Profile Visibility',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 3.h),

          _buildSettingTile(
            context,
            'Public Discovery',
            'Allow others to find your profile through search and suggestions',
            privacySettings['publicDiscovery'] ?? true,
            'publicDiscovery',
          ),

          SizedBox(height: 1.h),

          _buildSettingTile(
            context,
            'Contacts Only Mode',
            'Only people in your contacts can find and message you',
            privacySettings['contactOnlyMode'] ?? false,
            'contactOnlyMode',
          ),

          SizedBox(height: 1.h),

          _buildSettingTile(
            context,
            'Invisible Status',
            'Hide your online status from other users',
            privacySettings['invisibleStatus'] ?? false,
            'invisibleStatus',
          ),

          SizedBox(height: 3.h),

          // Privacy Information
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withAlpha(77),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Privacy settings help control who can discover and interact with your profile.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.primaryColor,
                          height: 1.3,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String description,
    bool value,
    String key,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                ),
              ],
            ),
          ),
          SizedBox(width: 3.w),
          Switch(
            value: value,
            onChanged: (newValue) {
              final updatedSettings = Map<String, bool>.from(privacySettings);
              updatedSettings[key] = newValue;

              // Handle mutual exclusivity
              if (key == 'contactOnlyMode' && newValue) {
                updatedSettings['publicDiscovery'] = false;
              } else if (key == 'publicDiscovery' && newValue) {
                updatedSettings['contactOnlyMode'] = false;
              }

              onSettingsChanged(updatedSettings);
            },
            activeThumbColor: AppTheme.lightTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}
