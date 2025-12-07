import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationPreferencesWidget extends StatelessWidget {
  final Map<String, bool> notificationSettings;
  final Map<String, bool> socialSettings;
  final Function(Map<String, bool>) onNotificationSettingsChanged;
  final Function(Map<String, bool>) onSocialSettingsChanged;

  const NotificationPreferencesWidget({
    Key? key,
    required this.notificationSettings,
    required this.socialSettings,
    required this.onNotificationSettingsChanged,
    required this.onSocialSettingsChanged,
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
            'Notification Preferences',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 3.h),

          // Profile-related notifications
          Text(
            'Profile Activity',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 1.h),

          _buildNotificationTile(
            context,
            'New Follower Requests',
            'Get notified when someone wants to follow you',
            Icons.person_add,
            notificationSettings['followerRequests'] ?? true,
            'followerRequests',
            isNotification: true,
          ),

          _buildNotificationTile(
            context,
            'Language Partner Suggestions',
            'Receive suggestions for new language practice partners',
            Icons.translate,
            notificationSettings['languagePartnerSuggestions'] ?? true,
            'languagePartnerSuggestions',
            isNotification: true,
          ),

          _buildNotificationTile(
            context,
            'Profile View Notifications',
            'Know when someone views your profile',
            Icons.visibility,
            notificationSettings['profileViews'] ?? false,
            'profileViews',
            isNotification: true,
          ),

          SizedBox(height: 3.h),

          // Social Features
          Text(
            'Social Features',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 1.h),

          _buildNotificationTile(
            context,
            'Share Activity Status',
            'Let others see when you\'re actively using the app',
            Icons.share,
            socialSettings['activitySharing'] ?? true,
            'activitySharing',
            isNotification: false,
          ),

          _buildNotificationTile(
            context,
            'Display Achievements',
            'Show your achievements on your profile',
            Icons.star,
            socialSettings['achievementDisplay'] ?? true,
            'achievementDisplay',
            isNotification: false,
          ),

          _buildNotificationTile(
            context,
            'Call Statistics Visibility',
            'Allow others to see your call statistics',
            Icons.bar_chart,
            socialSettings['callStatisticsVisibility'] ?? true,
            'callStatisticsVisibility',
            isNotification: false,
          ),

          SizedBox(height: 3.h),

          // Information box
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
                  iconName: 'notifications',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'You can also manage notification settings from your device\'s settings app.',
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

  Widget _buildNotificationTile(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    bool value,
    String key, {
    required bool isNotification,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppTheme.lightTheme.primaryColor,
              size: 20,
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
              if (isNotification) {
                final updatedSettings = Map<String, bool>.from(
                  notificationSettings,
                );
                updatedSettings[key] = newValue;
                onNotificationSettingsChanged(updatedSettings);
              } else {
                final updatedSettings = Map<String, bool>.from(socialSettings);
                updatedSettings[key] = newValue;
                onSocialSettingsChanged(updatedSettings);
              }
            },
            activeThumbColor: AppTheme.lightTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}
