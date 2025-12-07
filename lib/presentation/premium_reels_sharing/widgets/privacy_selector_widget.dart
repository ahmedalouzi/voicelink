import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class PrivacySelectorWidget extends StatelessWidget {
  final String selectedPrivacy;
  final Function(String) onPrivacyChanged;

  const PrivacySelectorWidget({
    Key? key,
    required this.selectedPrivacy,
    required this.onPrivacyChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Privacy',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withAlpha(13),
            border: Border.all(
              color: Colors.white.withAlpha(26),
            ),
          ),
          child: Column(
            children: [
              _buildPrivacyOption(
                'Public',
                'public',
                Icons.public,
                'Anyone can view',
              ),
              _buildPrivacyOption(
                'Friends',
                'friends',
                Icons.group,
                'Only your friends',
              ),
              _buildPrivacyOption(
                'Close Friends',
                'close_friends',
                Icons.star,
                'Your close friends list',
              ),
              _buildPrivacyOption(
                'Private',
                'private',
                Icons.lock,
                'Only you',
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyOption(
    String label,
    String value,
    IconData icon,
    String description, {
    bool isLast = false,
  }) {
    final isSelected = selectedPrivacy == value;

    return Column(
      children: [
        GestureDetector(
          onTap: () => onPrivacyChanged(value),
          child: Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color:
                  isSelected ? Colors.amber.withAlpha(26) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.amber : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.amber : Colors.white70,
                  size: 6.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: isSelected ? Colors.amber : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        description,
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.amber,
                  ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            color: Colors.white.withAlpha(26),
            height: 1,
          ),
      ],
    );
  }
}
