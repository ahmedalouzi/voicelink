import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'dart:io';

class VideoPreviewWidget extends StatelessWidget {
  final File videoFile;
  final VoidCallback onRemove;

  const VideoPreviewWidget({
    Key? key,
    required this.videoFile,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black,
        border: Border.all(
          color: Colors.amber.withAlpha(77),
          width: 2,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video placeholder with file info
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam_rounded,
                  size: 15.w,
                  color: Colors.amber,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Video Selected',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  videoFile.path.split('/').last,
                  style: GoogleFonts.poppins(
                    fontSize: 10.sp,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Remove button
          Positioned(
            top: 2.h,
            right: 2.h,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(153),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.red.withAlpha(128),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.red,
                  size: 20,
                ),
              ),
            ),
          ),

          // Premium badge
          Positioned(
            top: 2.h,
            left: 2.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.amber, Colors.orange],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.white, size: 16),
                  SizedBox(width: 1.w),
                  Text(
                    'Premium',
                    style: GoogleFonts.poppins(
                      fontSize: 10.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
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
