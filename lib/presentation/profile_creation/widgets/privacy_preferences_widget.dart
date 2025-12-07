import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PrivacyPreferencesWidget extends StatelessWidget {
  final String selectedVisibility;
  final Function(String) onVisibilityChanged;

  const PrivacyPreferencesWidget({
    Key? key,
    required this.selectedVisibility,
    required this.onVisibilityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),

          // Privacy Options
          Text(
            'Who can find your profile?',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),

          SizedBox(height: 1.h),

          Text(
            'Choose how discoverable you want to be on Callalo',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),

          SizedBox(height: 3.h),

          // Public Option
          _buildVisibilityOption(
            context: context,
            value: 'public',
            title: 'Public Profile',
            subtitle: 'Anyone can find and view your profile',
            description:
                'Your profile will appear in search results and language matching. Perfect for meeting new language partners from around the world.',
            icon: Icons.public,
            iconColor: AppTheme.successColor(true),
            benefits: [
              'Appear in global language searches',
              'Get matched with random users',
              'Maximum conversation opportunities',
            ],
          ),

          SizedBox(height: 3.h),

          // Contacts Only Option
          _buildVisibilityOption(
            context: context,
            value: 'contacts_only',
            title: 'Contacts Only',
            subtitle: 'Only people you\'ve talked with can find you',
            description:
                'Your profile is visible to users you\'ve had conversations with. Good balance between privacy and discoverability.',
            icon: Icons.people_outline,
            iconColor: AppTheme.lightTheme.primaryColor,
            benefits: [
              'Visible to previous conversation partners',
              'Limited search appearance',
              'Controlled social network',
            ],
          ),

          SizedBox(height: 3.h),

          // Private Option
          _buildVisibilityOption(
            context: context,
            value: 'private',
            title: 'Private Profile',
            subtitle: 'Hidden from search and discovery',
            description:
                'Your profile won\'t appear in searches or random matching. You can still initiate conversations but others can\'t find you.',
            icon: Icons.visibility_off_outlined,
            iconColor: AppTheme.warningColor(true),
            benefits: [
              'Complete privacy protection',
              'No unwanted contact requests',
              'You control all interactions',
            ],
          ),

          SizedBox(height: 4.h),

          // Privacy Info Card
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
                      Icons.security_outlined,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 6.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Your Privacy Matters',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildPrivacyPoint(
                  context: context,
                  icon: Icons.lock_outline,
                  text: 'You can change this setting anytime in your profile',
                ),
                _buildPrivacyPoint(
                  context: context,
                  icon: Icons.report_outlined,
                  text: 'All users can be blocked and reported if needed',
                ),
                _buildPrivacyPoint(
                  context: context,
                  icon: Icons.verified_user_outlined,
                  text: 'Your personal information is always protected',
                ),
                _buildPrivacyPoint(
                  context: context,
                  icon: Icons.visibility_outlined,
                  text: 'Control what information others can see',
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Recommendation
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.successColor(true).withAlpha(26),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.successColor(true).withAlpha(77),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.recommend_outlined,
                  color: AppTheme.successColor(true),
                  size: 5.w,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Recommended: Start with "Public" to maximize your language learning opportunities!',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.successColor(true),
                      fontWeight: FontWeight.w500,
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

  Widget _buildVisibilityOption({
    required BuildContext context,
    required String value,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color iconColor,
    required List<String> benefits,
  }) {
    final bool isSelected = selectedVisibility == value;

    return GestureDetector(
      onTap: () => onVisibilityChanged(value),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppTheme.lightTheme.primaryColor.withAlpha(26)
                  : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
            width: isSelected ? 2 : 1,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: AppTheme.lightTheme.primaryColor.withAlpha(51),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                  : [
                    BoxShadow(
                      color: AppTheme.shadowLight,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(51),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 6.w),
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
                        ).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isSelected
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
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                      size: 4.w,
                    ),
                  ),
              ],
            ),

            SizedBox(height: 2.h),

            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),

            SizedBox(height: 2.h),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  benefits
                      .map(
                        (benefit) => Container(
                          margin: EdgeInsets.only(bottom: 0.5.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                color: iconColor,
                                size: 4.w,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  benefit,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color: iconColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyPoint({
    required BuildContext context,
    required IconData icon,
    required String text,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.lightTheme.primaryColor, size: 4.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
