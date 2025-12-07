import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final Map<String, dynamic> userProfile;
  final bool isOwnProfile;

  const ProfileHeaderWidget({
    Key? key,
    required this.userProfile,
    required this.isOwnProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Cover Image
        Container(
          height: 45.h,
          width: double.infinity,
          child: CustomImageWidget(
            imageUrl: userProfile['coverImage'] as String? ?? '',
            width: double.infinity,
            height: 45.h,
            fit: BoxFit.cover,
            semanticLabel:
                userProfile['coverSemanticLabel'] as String? ??
                'Profile cover image',
          ),
        ),

        // Gradient Overlay
        Container(
          height: 45.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withAlpha(77), Colors.black.withAlpha(179)],
            ),
          ),
        ),

        // Profile Content
        Positioned(
          bottom: 4.h,
          left: 4.w,
          right: 4.w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Profile Avatar
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: ClipOval(
                      child: CustomImageWidget(
                        imageUrl: userProfile['avatar'] as String? ?? '',
                        width: 20.w,
                        height: 20.w,
                        fit: BoxFit.cover,
                        semanticLabel:
                            userProfile['semanticLabel'] as String? ??
                            'Profile picture',
                      ),
                    ),
                  ),

                  SizedBox(width: 4.w),

                  // Profile Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                userProfile['displayName'] as String? ??
                                    'Unknown User',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (userProfile['isVerified'] as bool? ??
                                false) ...[
                              SizedBox(width: 1.w),
                              CustomIconWidget(
                                iconName: 'verified',
                                color: Colors.blue,
                                size: 20,
                              ),
                            ],
                          ],
                        ),

                        SizedBox(height: 1.h),

                        Text(
                          userProfile['username'] as String? ?? '@unknown',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withAlpha(230),
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        SizedBox(height: 2.h),

                        // Language Badges
                        Wrap(
                          spacing: 1.w,
                          runSpacing: 1.h,
                          children:
                              (userProfile['languages'] as List<String>? ?? [])
                                  .take(3)
                                  .map(
                                    (language) => Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.w,
                                        vertical: 0.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(51),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white.withAlpha(77),
                                        ),
                                      ),
                                      child: Text(
                                        language,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
