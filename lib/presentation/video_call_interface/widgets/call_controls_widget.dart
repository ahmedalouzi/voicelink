import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CallControlsWidget extends StatelessWidget {
  final bool isVisible;
  final bool isMuted;
  final bool isCameraOn;
  final bool isSpeakerOn;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCamera;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onLanguageSettings;
  final VoidCallback onEndCall;

  const CallControlsWidget({
    super.key,
    required this.isVisible,
    required this.isMuted,
    required this.isCameraOn,
    required this.isSpeakerOn,
    required this.onToggleMute,
    required this.onToggleCamera,
    required this.onToggleSpeaker,
    required this.onLanguageSettings,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      bottom: isVisible ? 4.h : -15.h,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Mute/Unmute
              _buildControlButton(
                iconName: isMuted ? 'mic_off' : 'mic',
                isActive: !isMuted,
                onTap: onToggleMute,
                backgroundColor:
                    isMuted ? AppTheme.lightTheme.colorScheme.error : null,
              ),

              // Camera On/Off
              _buildControlButton(
                iconName: isCameraOn ? 'videocam' : 'videocam_off',
                isActive: isCameraOn,
                onTap: onToggleCamera,
                backgroundColor:
                    !isCameraOn ? AppTheme.lightTheme.colorScheme.error : null,
              ),

              // Speaker Toggle
              _buildControlButton(
                iconName: isSpeakerOn ? 'volume_up' : 'hearing',
                isActive: isSpeakerOn,
                onTap: onToggleSpeaker,
              ),

              // Language Settings
              _buildControlButton(
                iconName: 'translate',
                isActive: true,
                onTap: onLanguageSettings,
                backgroundColor: AppTheme.accentColor(false),
              ),

              // End Call
              _buildControlButton(
                iconName: 'call_end',
                isActive: false,
                onTap: onEndCall,
                backgroundColor: AppTheme.lightTheme.colorScheme.error,
                size: 16.w,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required String iconName,
    required bool isActive,
    required VoidCallback onTap,
    Color? backgroundColor,
    double? size,
  }) {
    final buttonSize = size ?? 12.w;
    final effectiveBackgroundColor = backgroundColor ??
        (isActive
            ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8)
            : Colors.white.withValues(alpha: 0.2));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: iconName,
            color: Colors.white,
            size: buttonSize * 0.4,
          ),
        ),
      ),
    );
  }
}
