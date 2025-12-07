import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoOverlayWidget extends StatelessWidget {
  final bool isControlsVisible;
  final VoidCallback onToggleControls;
  final VoidCallback onSwitchCamera;
  final String? originalText;
  final String? translatedText;

  const VideoOverlayWidget({
    super.key,
    required this.isControlsVisible,
    required this.onToggleControls,
    required this.onSwitchCamera,
    this.originalText,
    this.translatedText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggleControls,
      onDoubleTap: onSwitchCamera,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.transparent,
        child: Stack(
          children: [
            // Call duration and status indicators
            if (isControlsVisible)
              Positioned(
                top: 8.h,
                left: 4.w,
                right: 4.w,
                child: _buildStatusBar(context),
              ),

            // Translation overlay
            Positioned(
              bottom: 20.h,
              left: 4.w,
              right: 4.w,
              child: _buildTranslationOverlay(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Call duration
          Row(
            children: [
              CustomIconWidget(
                iconName: 'access_time',
                color: Colors.white,
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                '05:42',
                style: AppTheme.dataTextStyle(
                  isLight: false,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          // Connection quality
          Row(
            children: [
              CustomIconWidget(
                iconName: 'signal_cellular_4_bar',
                color: AppTheme.successColor(false),
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                'HD',
                style: AppTheme.dataTextStyleBold(
                  isLight: false,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          // Translation status
          Row(
            children: [
              CustomIconWidget(
                iconName: 'translate',
                color: AppTheme.accentColor(false),
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                'EN→ES',
                style: AppTheme.dataTextStyleBold(
                  isLight: false,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationOverlay(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: 15.h,
        minHeight: 8.h,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.accentColor(false).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Translation header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: AppTheme.accentColor(false).withValues(alpha: 0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'record_voice_over',
                  color: AppTheme.accentColor(false),
                  size: 18,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Live Translation',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                CustomIconWidget(
                  iconName: 'keyboard_arrow_up',
                  color: Colors.white70,
                  size: 20,
                ),
              ],
            ),
          ),

          // Translation content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Original text
                  if (originalText != null && originalText!.isNotEmpty)
                    Text(
                      originalText!,
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Text(
                      'Listening...',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white54,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                  SizedBox(height: 0.5.h),

                  // Translated text
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          translatedText ?? 'Translation will appear here...',
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: translatedText != null ? Colors.white : Colors.white54,
                            fontStyle: translatedText == null ? FontStyle.italic : FontStyle.normal,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      GestureDetector(
                        onTap: () {
                          // Play translated audio
                        },
                        child: Container(
                          padding: EdgeInsets.all(1.w),
                          decoration: BoxDecoration(
                            color: AppTheme.accentColor(false)
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: CustomIconWidget(
                            iconName: 'volume_up',
                            color: AppTheme.accentColor(false),
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
