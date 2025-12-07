import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../core/app_export.dart';

class RemoteVideoWidget extends StatefulWidget {
  final String participantName;
  final String participantAvatar;
  final bool isVideoEnabled;
  final bool isSpeaking;
  final VoidCallback? onTap;
  final MediaStream? remoteStream;

  const RemoteVideoWidget({
    super.key,
    required this.participantName,
    required this.participantAvatar,
    required this.isVideoEnabled,
    required this.isSpeaking,
    this.onTap,
    this.remoteStream,
  });

  @override
  State<RemoteVideoWidget> createState() => _RemoteVideoWidgetState();
}

class _RemoteVideoWidgetState extends State<RemoteVideoWidget> {
  double _zoomLevel = 1.0;
  Offset _panOffset = Offset.zero;
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();

  @override
  void initState() {
    super.initState();
    _remoteRenderer.initialize();
    _updateRenderer();
  }

  @override
  void didUpdateWidget(RemoteVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.remoteStream != widget.remoteStream) {
      _updateRenderer();
    }
  }

  void _updateRenderer() {
    if (widget.remoteStream != null) {
      _remoteRenderer.srcObject = widget.remoteStream;
    } else {
      _remoteRenderer.srcObject = null;
    }
  }

  @override
  void dispose() {
    _remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.onTap != null) {
          HapticFeedback.lightImpact();
          widget.onTap!();
        }
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Stack(
          children: [
            // Remote video or avatar
            Transform.scale(
              scale: _zoomLevel,
              child: Transform.translate(
                offset: _panOffset,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: widget.isVideoEnabled
                      ? _buildVideoView()
                      : _buildAvatarView(),
                ),
              ),
            ),

            // Speaking indicator - simple border
            if (widget.isSpeaking)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.lightTheme.primaryColor,
                      width: 3,
                    ),
                  ),
                ),
              ),

            // Participant name - simple label
            Positioned(
              top: 8.h,
              left: 4.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                color: Colors.black.withValues(alpha: 0.6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.isSpeaking)
                      Padding(
                        padding: EdgeInsets.only(right: 2.w),
                        child: Icon(
                          Icons.graphic_eq,
                          color: AppTheme.lightTheme.primaryColor,
                          size: 16,
                        ),
                      ),
                    Text(
                      widget.participantName,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Zoom controls - minimal
            if (_zoomLevel > 1.0)
              Positioned(
                bottom: 20.h,
                right: 4.w,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  color: Colors.black.withValues(alpha: 0.7),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(_zoomLevel * 100).toInt()}%',
                        style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _zoomLevel = 1.0;
                            _panOffset = Offset.zero;
                          });
                        },
                        child: Icon(
                          Icons.zoom_out_map,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoView() {
    if (widget.remoteStream != null) {
      return RTCVideoView(
        _remoteRenderer,
        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
      );
    }
    
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Center(
        child: Icon(
          Icons.video_call,
          color: Colors.white24,
          size: 80,
        ),
      ),
    );
  }

  Widget _buildAvatarView() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: CustomImageWidget(
                imageUrl: widget.participantAvatar,
                width: 30.w,
                height: 30.w,
                fit: BoxFit.cover,
                semanticLabel: "Profile photo of ${widget.participantName}",
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              widget.participantName,
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Camera is off',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
