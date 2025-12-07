import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../home_dashboard/widgets/bottom_navigation_widget.dart';
import './widgets/profile_action_buttons_widget.dart';
import './widgets/profile_bio_widget.dart';
import './widgets/profile_content_tabs_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/profile_stats_widget.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({Key? key}) : super(key: key);

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentBottomNavIndex = 4; // Profile tab index
  bool _isOwnProfile = true;
  bool _isFollowing = false;

  // Mock user profile data
  final Map<String, dynamic> _userProfile = {
    "id": "user_123",
    "username": "@alex_translator",
    "displayName": "Alex Johnson",
    "avatar":
        "https://images.unsplash.com/photo-1523893759231-add5de21db0f",
    "semanticLabel":
        "Professional headshot of a young person with short brown hair wearing a casual blue shirt",
    "coverImage":
        "https://images.unsplash.com/photo-1592007558313-b200290f7cc5",
    "coverSemanticLabel":
        "Scenic landscape background with mountains and blue sky",
    "bio":
        "🌍 Language enthusiast | 📱 Connecting people across cultures\n🎯 Fluent in 5 languages | 🚀 Love video calling!",
    "location": "New York, USA",
    "joinDate": "March 2024",
    "isVerified": true,
    "languages": ["English", "Spanish", "French", "Mandarin", "German"],
    "stats": {
      "followers": 1247,
      "following": 892,
      "callTime": "150h 32m",
      "posts": 45,
    },
  };

  // Mock content data
  final List<Map<String, dynamic>> _recentCalls = [
    {
      "id": 1,
      "participantName": "Maria Rodriguez",
      "avatar":
          "https://images.unsplash.com/photo-1734456611474-13245d164868",
      "semanticLabel": "Smiling woman with dark hair in professional attire",
      "duration": "25:18",
      "languages": ["EN", "ES"],
      "timestamp": "2 hours ago",
      "rating": 4.8,
    },
    {
      "id": 2,
      "participantName": "Chen Wei",
      "avatar":
          "https://images.unsplash.com/photo-1607765276167-33b95d782723",
      "semanticLabel": "Asian man with beard wearing dark clothing",
      "duration": "18:45",
      "languages": ["EN", "ZH"],
      "timestamp": "Yesterday",
      "rating": 5.0,
    },
  ];

  final List<Map<String, dynamic>> _achievements = [
    {
      "id": 1,
      "title": "Language Master",
      "description": "Completed 100+ calls in 5 languages",
      "icon": "translate",
      "color": Colors.blue,
      "unlockedDate": "2024-10-15",
    },
    {
      "id": 2,
      "title": "Social Butterfly",
      "description": "Connected with 50+ unique users",
      "icon": "people",
      "color": Colors.green,
      "unlockedDate": "2024-10-10",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Check if viewing own profile or someone else's
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      _isOwnProfile = arguments['isOwnProfile'] as bool? ?? true;
      if (!_isOwnProfile) {
        _currentBottomNavIndex = -1; // Hide bottom nav for other profiles
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleEditProfile() {
    Navigator.pushNamed(context, '/profile-settings');
  }

  void _handleFollowToggle() {
    setState(() {
      _isFollowing = !_isFollowing;
      if (_isFollowing) {
        _userProfile['stats']['followers'] += 1;
      } else {
        _userProfile['stats']['followers'] -= 1;
      }
    });
  }

  void _handleMessage() {
    // Navigate to chat or contact selection
    Navigator.pushNamed(context, '/contact-selection');
  }

  void _handleVideoCall() {
    Navigator.pushNamed(context, '/video-call-interface');
  }

  void _handleShareProfile() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: EdgeInsets.all(4.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12.w,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Share Profile',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 3.h),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'link',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 24,
                  ),
                  title: Text('Copy Profile Link'),
                  onTap: () {
                    Navigator.pop(context);
                    // Copy profile link to clipboard
                  },
                ),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'qr_code',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                  title: Text('Show QR Code'),
                  onTap: () {
                    Navigator.pop(context);
                    // Show QR code
                  },
                ),
                SizedBox(height: 2.h),
              ],
            ),
          ),
    );
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home-dashboard',
          (route) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, '/contact-selection');
        break;
      case 2:
        // Navigate to history
        break;
      case 3:
        Navigator.pushNamed(context, '/language-settings');
        break;
      case 4:
        // Already on profile
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 45.h,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.lightTheme.colorScheme.surface,
              elevation: 0,
              leading: IconButton(
                icon: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: CustomIconWidget(
                    iconName: 'share',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 24,
                  ),
                  onPressed: _handleShareProfile,
                ),
                if (_isOwnProfile)
                  IconButton(
                    icon: CustomIconWidget(
                      iconName: 'settings',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 24,
                    ),
                    onPressed:
                        () => Navigator.pushNamed(context, '/profile-settings'),
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: ProfileHeaderWidget(
                  userProfile: _userProfile,
                  isOwnProfile: _isOwnProfile,
                ),
              ),
            ),
          ];
        },
        body: Column(
          children: [
            // Profile Stats
            ProfileStatsWidget(stats: _userProfile['stats']),

            SizedBox(height: 2.h),

            // Bio Section
            ProfileBioWidget(
              bio: _userProfile['bio'] as String,
              location: _userProfile['location'] as String,
              joinDate: _userProfile['joinDate'] as String,
              languages: List<String>.from(_userProfile['languages']),
            ),

            SizedBox(height: 3.h),

            // Action Buttons
            ProfileActionButtonsWidget(
              isOwnProfile: _isOwnProfile,
              isFollowing: _isFollowing,
              onEditProfile: _handleEditProfile,
              onFollow: _handleFollowToggle,
              onMessage: _handleMessage,
              onVideoCall: _handleVideoCall,
            ),

            SizedBox(height: 2.h),

            // Content Tabs
            Expanded(
              child: ProfileContentTabsWidget(
                tabController: _tabController,
                recentCalls: _recentCalls,
                achievements: _achievements,
                isOwnProfile: _isOwnProfile,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          _isOwnProfile
              ? BottomNavigationWidget(
                currentIndex: _currentBottomNavIndex,
                onTap: _handleBottomNavTap,
              )
              : null,
    );
  }
}
