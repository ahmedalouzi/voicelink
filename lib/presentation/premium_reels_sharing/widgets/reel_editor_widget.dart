import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class ReelEditorWidget extends StatelessWidget {
  const ReelEditorWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withAlpha(13),
        border: Border.all(
          color: Colors.amber.withAlpha(51),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Edits',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEditOption(Icons.tune, 'Filters'),
              _buildEditOption(Icons.music_note, 'Music'),
              _buildEditOption(Icons.text_fields, 'Text'),
              _buildEditOption(Icons.auto_fix_high, 'Effects'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditOption(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.amber.withAlpha(26),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.amber.withAlpha(77),
              width: 1,
            ),
          ),
          child: Icon(icon, color: Colors.amber, size: 6.w),
        ),
        SizedBox(height: 1.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 9.sp,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
