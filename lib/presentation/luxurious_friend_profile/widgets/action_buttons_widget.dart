import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class ActionButtonsWidget extends StatelessWidget {
  final String friendshipStatus;
  final VoidCallback onFriendAction;
  final String friendId;

  const ActionButtonsWidget({
    Key? key,
    required this.friendshipStatus,
    required this.onFriendAction,
    required this.friendId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          // Friend action button
          Expanded(
            flex: 2,
            child: _buildFriendButton(),
          ),
          SizedBox(width: 3.w),
          // Message button
          Expanded(
            child: _buildIconButton(
              Icons.message_rounded,
              'Message',
              () {
                // Navigate to chat
              },
            ),
          ),
          SizedBox(width: 3.w),
          // Video call button
          Expanded(
            child: _buildIconButton(
              Icons.videocam_rounded,
              'Call',
              () {
                // Start video call
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendButton() {
    String label;
    IconData icon;
    Color backgroundColor;

    switch (friendshipStatus) {
      case 'accepted':
        label = 'Friends';
        icon = Icons.check_circle_rounded;
        backgroundColor = Colors.green;
        break;
      case 'pending':
        label = 'Pending';
        icon = Icons.schedule_rounded;
        backgroundColor = Colors.orange;
        break;
      default:
        label = 'Add Friend';
        icon = Icons.person_add_rounded;
        backgroundColor = Colors.amber;
    }

    return ElevatedButton(
      onPressed: friendshipStatus == 'none' ? onFriendAction : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        disabledBackgroundColor: backgroundColor.withAlpha(153),
        padding: EdgeInsets.symmetric(vertical: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 5.w, color: Colors.white),
          SizedBox(width: 2.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withAlpha(26),
        padding: EdgeInsets.symmetric(vertical: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Colors.amber.withAlpha(77),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 6.w, color: Colors.amber),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9.sp,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
