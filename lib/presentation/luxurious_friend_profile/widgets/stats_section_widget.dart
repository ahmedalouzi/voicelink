import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class StatsSectionWidget extends StatelessWidget {
  final int reelsCount;
  final int friendsCount;

  const StatsSectionWidget({
    Key? key,
    required this.reelsCount,
    required this.friendsCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withAlpha(26),
            Colors.purple.withAlpha(26),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.amber.withAlpha(51),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Icons.video_library_rounded,
            reelsCount.toString(),
            'Reels',
          ),
          _buildDivider(),
          _buildStatItem(
            Icons.group_rounded,
            friendsCount.toString(),
            'Friends',
          ),
          _buildDivider(),
          _buildStatItem(
            Icons.visibility_rounded,
            '${(reelsCount * 150).toString()}+',
            'Views',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.amber,
          size: 8.w,
        ),
        SizedBox(height: 1.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.sp,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 8.h,
      width: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.amber.withAlpha(128),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
