import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const ProfileHeaderWidget({
    Key? key,
    this.profileData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final avatarUrl = profileData?['avatar_url'] as String? ?? '';
    final fullName = profileData?['full_name'] as String? ?? 'User';
    final username = profileData?['username'] as String? ?? '';
    final isOnline = profileData?['is_online'] as bool? ?? false;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Cover image with gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF2D1B4E),
                const Color(0xFF0A0A0A).withAlpha(204),
              ],
            ),
          ),
        ),

        // Animated background pattern
        Positioned.fill(
          child: Opacity(
            opacity: 0.1,
            child: Image.network(
              'https://images.unsplash.com/photo-1557683316-973673baf926',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),

        // Profile content
        Positioned(
          bottom: 3.h,
          left: 0,
          right: 0,
          child: Column(
            children: [
              // Profile picture with premium ring
              Stack(
                alignment: Alignment.center,
                children: [
                  // Premium ring animation
                  Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Colors.amber, Colors.orange],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withAlpha(128),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  ),
                  // Profile picture
                  Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.black,
                        width: 4,
                      ),
                    ),
                    child: ClipOval(
                      child: avatarUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: avatarUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[800],
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.amber,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  _buildDefaultAvatar(fullName),
                            )
                          : _buildDefaultAvatar(fullName),
                    ),
                  ),
                  // Online indicator
                  if (isOnline)
                    Positioned(
                      bottom: 2.w,
                      right: 2.w,
                      child: Container(
                        width: 5.w,
                        height: 5.w,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              SizedBox(height: 2.h),

              // Name and username
              Text(
                fullName,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withAlpha(128),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              if (username.isNotEmpty) ...[
                SizedBox(height: 0.5.h),
                Text(
                  '@$username',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: Colors.amber,
                    shadows: [
                      Shadow(
                        color: Colors.black.withAlpha(128),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ],

              // Premium badge
              SizedBox(height: 1.h),
              Container(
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
                      'Premium Member',
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar(String name) {
    return Container(
      color: Colors.amber,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}
