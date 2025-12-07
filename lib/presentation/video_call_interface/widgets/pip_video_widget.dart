import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../core/app_export.dart';

class PipVideoWidget extends StatefulWidget {
  final bool isVisible;
  final MediaStream? localStream;
  final VoidCallback? onSwitchCamera;

  const PipVideoWidget({
    super.key,
    required this.isVisible,
    this.localStream,
    this.onSwitchCamera,
  });

  @override
  State<PipVideoWidget> createState() => _PipVideoWidgetState();
}

class _PipVideoWidgetState extends State<PipVideoWidget> {
  Offset _position = Offset(70.w, 15.h);
  double _width = 25.w;
  double _height = 15.h;
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();

  @override
  void initState() {
    super.initState();
    _localRenderer.initialize();
    _updateRenderer();
  }

  @override
  void didUpdateWidget(PipVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localStream != widget.localStream) {
      _updateRenderer();
    }
  }

  void _updateRenderer() {
    if (widget.localStream != null) {
      _localRenderer.srcObject = widget.localStream;
    } else {
      _localRenderer.srcObject = null;
    }
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _position = Offset(
              (_position.dx + details.delta.dx).clamp(0.0, 100.w - _width),
              (_position.dy + details.delta.dy).clamp(0.0, 100.h - _height),
            );
          });
        },
        onScaleUpdate: (details) {
          setState(() {
            _width = (_width * details.scale).clamp(20.w, 40.w);
            _height = (_height * details.scale).clamp(12.h, 25.h);
          });
        },
        child: Container(
          width: _width,
          height: _height,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                // Local video preview
                widget.localStream != null
                    ? RTCVideoView(
                        _localRenderer,
                        mirror: true,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Colors.black87,
                        child: Center(
                          child: CustomIconWidget(
                            iconName: 'person',
                            color: Colors.white54,
                            size: _width * 0.3,
                          ),
                        ),
                      ),

                // Camera switch button
                Positioned(
                  top: 1.w,
                  right: 1.w,
                  child: GestureDetector(
                    onTap: widget.onSwitchCamera,
                    child: Container(
                      padding: EdgeInsets.all(1.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: CustomIconWidget(
                        iconName: 'flip_camera_ios',
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ),

                // Drag indicator
                Positioned(
                  bottom: 1.w,
                  left: 1.w,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: CustomIconWidget(
                      iconName: 'drag_indicator',
                      color: Colors.white54,
                      size: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
