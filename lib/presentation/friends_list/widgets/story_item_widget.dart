import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StoryItemWidget extends StatelessWidget {
  final Map<String, dynamic> friend;
  final bool hasStory;
  final VoidCallback onTap;

  const StoryItemWidget({
    Key? key,
    required this.friend,
    this.hasStory = false,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hasStory ? onTap : null,
      child: Container(
        width: 18.w,
        margin: EdgeInsets.only(right: 3.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                // Story ring (Instagram gradient)
                if (hasStory)
                  Container(
                    width: 15.w,
                    height: 15.w,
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

                // Profile Image
                Container(
                  width: 15.w,
                  height: 15.w,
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
                        imageUrl: friend['avatar'] as String? ?? '',
                        width: 15.w,
                        height: 15.w,
                        fit: BoxFit.cover,
                        semanticLabel: friend['semanticLabel'] as String? ??
                            'Friend profile picture',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.5.h),
            Text(
              (friend['name'] as String? ?? 'Unknown')
                  .split(' ')
                  .first
                  .toLowerCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w500,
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
