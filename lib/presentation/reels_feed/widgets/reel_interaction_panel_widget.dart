import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/premium_reel_model.dart';

class ReelInteractionPanelWidget extends StatelessWidget {
  final PremiumReelModel reel;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onProfileTap;

  const ReelInteractionPanelWidget({
    Key? key,
    required this.reel,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onProfileTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 4.w,
      bottom: 15.h,
      child: Column(
        children: [
          // Profile picture button
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipOval(
                child: CustomImageWidget(
                  imageUrl:
                      'https://images.unsplash.com/photo-1633332755192-727a05c4013d',
                  width: 12.w,
                  height: 12.w,
                  fit: BoxFit.cover,
                  semanticLabel: 'Creator profile',
                ),
              ),
            ),
          ),

          SizedBox(height: 3.h),

          // Like button
          _buildInteractionButton(
            context,
            icon: 'favorite',
            label: '${reel.viewCount}',
            onTap: onLike,
          ),

          SizedBox(height: 2.h),

          // Comment button
          _buildInteractionButton(
            context,
            icon: 'comment',
            label: '0',
            onTap: onComment,
          ),

          SizedBox(height: 2.h),

          // Share button
          _buildInteractionButton(
            context,
            icon: 'share',
            label: 'Share',
            onTap: onShare,
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionButton(
    BuildContext context, {
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withAlpha(77),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: icon,
              color: Colors.white,
              size: 28,
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
