import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/premium_reel_model.dart';
import '../../services/friends_service.dart';
import '../../services/reels_service.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/reels_grid_widget.dart';
import './widgets/stats_section_widget.dart';

class LuxuriousFriendProfileScreen extends StatefulWidget {
  final String friendId;

  const LuxuriousFriendProfileScreen({
    Key? key,
    required this.friendId,
  }) : super(key: key);

  @override
  State<LuxuriousFriendProfileScreen> createState() =>
      _LuxuriousFriendProfileScreenState();
}

class _LuxuriousFriendProfileScreenState
    extends State<LuxuriousFriendProfileScreen> {
  final FriendsService _friendsService = FriendsService();
  final ReelsService _reelsService = ReelsService();

  Map<String, dynamic>? _profileData;
  List<PremiumReelModel> _reels = [];
  bool _isLoading = true;
  String _friendshipStatus = 'none';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final profileData =
          await _friendsService.getFriendProfile(widget.friendId);
      final reels = await _reelsService.getFriendReels(widget.friendId);
      final status =
          await _friendsService.checkFriendshipStatus(widget.friendId);

      setState(() {
        _profileData = profileData;
        _reels = reels;
        _friendshipStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    }
  }

  Future<void> _handleFriendAction() async {
    try {
      if (_friendshipStatus == 'none') {
        await _friendsService.sendFriendRequest(widget.friendId);
        setState(() => _friendshipStatus = 'pending');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Friend request sent!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
              ),
            )
          : Stack(
              children: [
                // Premium gradient background
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF2D1B4E).withAlpha(128),
                        const Color(0xFF0A0A0A),
                      ],
                    ),
                  ),
                ),

                // Content
                CustomScrollView(
                  slivers: [
                    // Premium parallax header
                    SliverAppBar(
                      expandedHeight: 35.h,
                      pinned: true,
                      backgroundColor: Colors.transparent,
                      flexibleSpace: FlexibleSpaceBar(
                        background: ProfileHeaderWidget(
                          profileData: _profileData?['profile'],
                        ),
                      ),
                      leading: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(128),
                            shape: BoxShape.circle,
                          ),
                          child:
                              const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                      ),
                    ),

                    // Profile content
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          SizedBox(height: 2.h),

                          // Stats section
                          StatsSectionWidget(
                            reelsCount: _profileData?['reels_count'] ?? 0,
                            friendsCount: _profileData?['friends_count'] ?? 0,
                          ),

                          SizedBox(height: 2.h),

                          // Action buttons
                          ActionButtonsWidget(
                            friendshipStatus: _friendshipStatus,
                            onFriendAction: _handleFriendAction,
                            friendId: widget.friendId,
                          ),

                          SizedBox(height: 3.h),

                          // Bio section
                          if (_profileData?['profile']?['bio'] != null)
                            _buildBioSection(),

                          SizedBox(height: 3.h),

                          // Reels grid title
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.video_library_rounded,
                                  color: Colors.amber,
                                  size: 6.w,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Premium Reels',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // Reels grid
                          ReelsGridWidget(reels: _reels),

                          SizedBox(height: 3.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildBioSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            _profileData?['profile']?['bio'] ?? '',
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
