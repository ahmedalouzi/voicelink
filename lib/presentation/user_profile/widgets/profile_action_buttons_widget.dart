import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProfileActionButtonsWidget extends StatelessWidget {
  final bool isOwnProfile;
  final bool isFollowing;
  final VoidCallback? onEditProfile;
  final VoidCallback? onFollow;
  final VoidCallback? onMessage;
  final VoidCallback? onVideoCall;

  const ProfileActionButtonsWidget({
    Key? key,
    required this.isOwnProfile,
    required this.isFollowing,
    this.onEditProfile,
    this.onFollow,
    this.onMessage,
    this.onVideoCall,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child:
          isOwnProfile
              ? _buildOwnProfileButtons(context)
              : _buildOtherProfileButtons(context),
    );
  }

  Widget _buildOwnProfileButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onEditProfile,
            icon: CustomIconWidget(
              iconName: 'edit',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 18,
            ),
            label: Text(
              'Edit Profile',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 0,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.lightTheme.colorScheme.outline),
          ),
          child: IconButton(
            onPressed: () {
              // Share profile functionality
            },
            icon: CustomIconWidget(
              iconName: 'share',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtherProfileButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: onFollow,
            icon: CustomIconWidget(
              iconName: isFollowing ? 'person_remove' : 'person_add',
              color:
                  isFollowing
                      ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                      : AppTheme.lightTheme.colorScheme.onPrimary,
              size: 18,
            ),
            label: Text(
              isFollowing ? 'Unfollow' : 'Follow',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color:
                    isFollowing
                        ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        : AppTheme.lightTheme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isFollowing
                      ? AppTheme.lightTheme.colorScheme.surface
                      : AppTheme.lightTheme.primaryColor,
              foregroundColor:
                  isFollowing
                      ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                      : AppTheme.lightTheme.colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
                side:
                    isFollowing
                        ? BorderSide(
                          color: AppTheme.lightTheme.colorScheme.outline,
                        )
                        : BorderSide.none,
              ),
              elevation: 0,
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onMessage,
            icon: CustomIconWidget(
              iconName: 'message',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 18,
            ),
            label: Text(
              'Message',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.surface,
              foregroundColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
                side: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline,
                ),
              ),
              elevation: 0,
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.lightTheme.primaryColor,
          ),
          child: IconButton(
            onPressed: onVideoCall,
            icon: CustomIconWidget(
              iconName: 'videocam',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
