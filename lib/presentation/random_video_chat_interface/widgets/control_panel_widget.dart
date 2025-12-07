import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ControlPanelWidget extends StatelessWidget {
  final bool isVideoOn;
  final bool isFrontCamera;
  final bool isTranslationActive;
  final VoidCallback onVideoToggle;
  final VoidCallback onNextUser;
  final VoidCallback onCameraSwitch;
  final VoidCallback onMessageTap;
  final VoidCallback onTranslationToggle;
  final VoidCallback? onAddFriend;
  final VoidCallback? onViewProfile;

  const ControlPanelWidget({
    Key? key,
    required this.isVideoOn,
    required this.isFrontCamera,
    required this.isTranslationActive,
    required this.onVideoToggle,
    required this.onNextUser,
    required this.onCameraSwitch,
    required this.onMessageTap,
    required this.onTranslationToggle,
    this.onAddFriend,
    this.onViewProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildControlButton(
          icon: isVideoOn ? 'videocam' : 'videocam_off',
          onTap: onVideoToggle,
          isActive: isVideoOn,
        ),
        SizedBox(height: 3.h),
        _buildControlButton(icon: 'refresh', onTap: onNextUser, isActive: true),
        SizedBox(height: 3.h),
        _buildControlButton(
          icon: 'flip_camera_ios',
          onTap: onCameraSwitch,
          isActive: true,
        ),
        SizedBox(height: 3.h),
        _buildControlButton(
          icon: 'message',
          onTap: onMessageTap,
          isActive: true,
        ),
        SizedBox(height: 3.h),
        _buildControlButton(
          icon: 'translate',
          onTap: onTranslationToggle,
          isActive: isTranslationActive,
        ),
        if (onAddFriend != null) ...[
          SizedBox(height: 3.h),
          _buildControlButton(
            icon: 'person_add',
            onTap: onAddFriend!,
            isActive: true,
          ),
        ],
        if (onViewProfile != null) ...[
          SizedBox(height: 3.h),
          _buildControlButton(
            icon: 'person',
            onTap: onViewProfile!,
            isActive: true,
          ),
        ],
      ],
    );
  }

  Widget _buildControlButton({
    required String icon,
    required VoidCallback onTap,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 14.w,
        height: 14.w,
        decoration: BoxDecoration(
          color:
              isActive
                  ? Colors.white.withAlpha(230)
                  : Colors.white.withAlpha(128),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(51),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color:
                isActive
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 28,
          ),
        ),
      ),
    );
  }
}
