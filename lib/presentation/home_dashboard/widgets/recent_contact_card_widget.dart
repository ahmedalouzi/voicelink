import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RecentContactCardWidget extends StatelessWidget {
  final Map<String, dynamic> contact;
  final bool hasStory;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const RecentContactCardWidget({
    Key? key,
    required this.contact,
    this.hasStory = false,
    required this.onTap,
    required this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isOnline = contact['isOnline'] as bool? ?? false;
    final String lastSeen = contact['lastSeen'] as String? ?? '';

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 20.w,
        margin: EdgeInsets.only(right: 3.w),
        child: Column(
          children: [
            Stack(
              children: [
                // Story ring overlay (Instagram-style gradient border)
                if (hasStory)
                  Container(
                    width: 18.w,
                    height: 18.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFF58529),
                          Color(0xFFDD2A7B),
                          Color(0xFF8134AF),
                          Color(0xFF515BD4),
                        ],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                  ),

                // White padding ring
                Container(
                  width: 18.w,
                  height: 18.w,
                  padding: EdgeInsets.all(hasStory ? 2 : 0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasStory
                        ? AppTheme.lightTheme.scaffoldBackgroundColor
                        : Colors.transparent,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: hasStory
                          ? null
                          : Border.all(
                              color: AppTheme.lightTheme.colorScheme.outline,
                              width: 1,
                            ),
                    ),
                    child: ClipOval(
                      child: CustomImageWidget(
                        imageUrl: contact['avatar'] as String? ?? '',
                        width: 18.w,
                        height: 18.w,
                        fit: BoxFit.cover,
                        semanticLabel: contact['semanticLabel'] as String? ??
                            'Contact profile picture',
                      ),
                    ),
                  ),
                ),

                // Online status indicator
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 5.w,
                      height: 5.w,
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
            SizedBox(height: 1.h),
            Text(
              contact['name'] as String? ?? 'Unknown',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 0.5.h),
            Text(
              isOnline ? 'Online' : lastSeen,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isOnline
                        ? AppTheme.successColor(true)
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
