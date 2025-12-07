import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FriendListItemWidget extends StatelessWidget {
  final Map<String, dynamic> friend;
  final Widget actionButtons;

  const FriendListItemWidget({
    Key? key,
    required this.friend,
    required this.actionButtons,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String name = friend['name'] as String? ?? 'Unknown';
    final String avatar = friend['avatar'] as String? ?? '';
    final String semanticLabel = friend['semanticLabel'] as String? ?? '';
    final bool isOnline = friend['isOnline'] as bool? ?? false;
    final String lastSeen = friend['lastSeen'] as String? ?? '';
    final int mutualFriends = friend['mutualFriends'] as int? ?? 0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: Row(
        children: [
          // Profile Image
          Stack(
            children: [
              Container(
                width: 14.w,
                height: 14.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    width: 1,
                  ),
                ),
                child: ClipOval(
                  child: CustomImageWidget(
                    imageUrl: avatar,
                    width: 14.w,
                    height: 14.w,
                    fit: BoxFit.cover,
                    semanticLabel: semanticLabel,
                  ),
                ),
              ),

              // Online indicator
              if (isOnline)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 4.w,
                    height: 4.w,
                    decoration: BoxDecoration(
                      color: AppTheme.successColor(true),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(width: 3.w),

          // Friend Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  isOnline ? lastSeen : lastSeen,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isOnline
                            ? AppTheme.successColor(true)
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
                if (mutualFriends > 0) ...[
                  SizedBox(height: 0.3.h),
                  Text(
                    '$mutualFriends mutual friends',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ],
            ),
          ),

          // Action Buttons
          actionButtons,
        ],
      ),
    );
  }
}
