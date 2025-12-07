import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FriendActionButtonsWidget extends StatelessWidget {
  final VoidCallback onVideoCall;
  final VoidCallback onVoiceCall;
  final VoidCallback onMessage;

  const FriendActionButtonsWidget({
    Key? key,
    required this.onVideoCall,
    required this.onVoiceCall,
    required this.onMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Video Call Button
        Container(
          width: 9.w,
          height: 9.w,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: onVideoCall,
            icon: CustomIconWidget(
              iconName: 'videocam',
              color: AppTheme.lightTheme.primaryColor,
              size: 18,
            ),
            padding: EdgeInsets.zero,
          ),
        ),

        SizedBox(width: 2.w),

        // Voice Call Button
        Container(
          width: 9.w,
          height: 9.w,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.secondary
                .withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: onVoiceCall,
            icon: CustomIconWidget(
              iconName: 'call',
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 18,
            ),
            padding: EdgeInsets.zero,
          ),
        ),

        SizedBox(width: 2.w),

        // Message Button
        Container(
          width: 9.w,
          height: 9.w,
          decoration: BoxDecoration(
            color:
                AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: onMessage,
            icon: CustomIconWidget(
              iconName: 'chat',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              size: 18,
            ),
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
