import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/user_story_model.dart';
import '../../services/stories_service.dart';
import '../../services/supabase_service.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/connection_status_widget.dart';
import './widgets/country_selection_bottom_sheet.dart';
import './widgets/country_selector_widget.dart';
import './widgets/recent_call_item_widget.dart';
import './widgets/recent_contact_card_widget.dart';
import './widgets/reels_quick_access_button_widget.dart';
import './widgets/start_call_button_widget.dart';
import './widgets/stories_list_widget.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({Key? key}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard>
    with TickerProviderStateMixin {
  int _currentBottomNavIndex = 0;
  bool _isConnected = true;
  String _currentTranslationPair = 'EN → ES';
  String _selectedCountry = 'United States';
  String _selectedCountryFlag = '🇺🇸';
  late AnimationController _refreshController;
  final StoriesService _storiesService = StoriesService();
  final SupabaseService _supabaseService = SupabaseService.instance;
  Map<String, List<UserStory>> _userStories = {};
  String? _userProfileImageUrl;

  // Mock data for recent contacts
  final List<Map<String, dynamic>> _recentContacts = [
    {
      "id": 1,
      "name": "Maria Rodriguez",
      "avatar": "https://images.unsplash.com/photo-1706565029882-6f25f1d9af65",
      "semanticLabel":
          "Professional headshot of a Hispanic woman with long dark hair wearing a white blazer",
      "isOnline": true,
      "lastSeen": "2 min ago",
    },
    {
      "id": 2,
      "name": "Chen Wei",
      "avatar": "https://images.unsplash.com/photo-1687256457585-3608dfa736c5",
      "semanticLabel":
          "Portrait of an Asian man with short black hair wearing a dark suit and tie",
      "isOnline": false,
      "lastSeen": "1 hour ago",
    },
    {
      "id": 3,
      "name": "Ahmed Hassan",
      "avatar": "https://images.unsplash.com/photo-1633367583895-08545d733dfe",
      "semanticLabel":
          "Professional photo of a Middle Eastern man with beard wearing a navy blue shirt",
      "isOnline": true,
      "lastSeen": "Online",
    },
    {
      "id": 4,
      "name": "Sophie Martin",
      "avatar": "https://images.unsplash.com/photo-1684306474841-e4f1aaf391d2",
      "semanticLabel":
          "Portrait of a young European woman with blonde hair wearing a light blue top",
      "isOnline": false,
      "lastSeen": "3 hours ago",
    },
    {
      "id": 5,
      "name": "Raj Patel",
      "avatar": "https://images.unsplash.com/photo-1584345735332-2d01205eeb9c",
      "semanticLabel":
          "Professional headshot of an Indian man with short dark hair wearing a white shirt",
      "isOnline": true,
      "lastSeen": "Online",
    },
  ];

  // Mock data for recent calls
  final List<Map<String, dynamic>> _recentCalls = [
    {
      "id": 1,
      "participantName": "Maria Rodriguez",
      "avatar": "https://images.unsplash.com/photo-1706565029882-6f25f1d9af65",
      "semanticLabel":
          "Professional headshot of a Hispanic woman with long dark hair wearing a white blazer",
      "duration": "15:32",
      "fromLanguage": "EN",
      "toLanguage": "ES",
      "timestamp": "2 hours ago",
      "isIncoming": true,
    },
    {
      "id": 2,
      "participantName": "Chen Wei",
      "avatar": "https://images.unsplash.com/photo-1687256457585-3608dfa736c5",
      "semanticLabel":
          "Portrait of an Asian man with short black hair wearing a dark suit and tie",
      "duration": "8:45",
      "fromLanguage": "EN",
      "toLanguage": "ZH",
      "timestamp": "Yesterday",
      "isIncoming": false,
    },
    {
      "id": 3,
      "participantName": "Ahmed Hassan",
      "avatar": "https://images.unsplash.com/photo-1633367583895-08545d733dfe",
      "semanticLabel":
          "Professional photo of a Middle Eastern man with beard wearing a navy blue shirt",
      "duration": "22:18",
      "fromLanguage": "EN",
      "toLanguage": "AR",
      "timestamp": "2 days ago",
      "isIncoming": true,
    },
    {
      "id": 4,
      "participantName": "Sophie Martin",
      "avatar": "https://images.unsplash.com/photo-1684306474841-e4f1aaf391d2",
      "semanticLabel":
          "Portrait of a young European woman with blonde hair wearing a light blue top",
      "duration": "12:07",
      "fromLanguage": "EN",
      "toLanguage": "FR",
      "timestamp": "3 days ago",
      "isIncoming": false,
    },
    {
      "id": 5,
      "participantName": "Raj Patel",
      "avatar": "https://images.unsplash.com/photo-1584345735332-2d01205eeb9c",
      "semanticLabel":
          "Professional headshot of an Indian man with short dark hair wearing a white shirt",
      "duration": "6:33",
      "fromLanguage": "EN",
      "toLanguage": "HI",
      "timestamp": "1 week ago",
      "isIncoming": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _loadStories();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final currentUser = _supabaseService.currentUser;
      if (currentUser != null) {
        final profile = await _supabaseService.getUserProfile(currentUser.id);
        if (profile != null && mounted) {
          setState(() {
            _userProfileImageUrl = profile['avatar_url'] as String?;
          });
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _loadStories() async {
    try {
      final stories = await _storiesService.fetchActiveStories();
      setState(() {
        _userStories = stories;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _handleStartVideoCall() {
    // Navigate to random video chat (Azar/Omegle style)
    Navigator.pushNamed(context, '/random-video-chat-interface');
  }

  void _handleContactTap(Map<String, dynamic> contact) {
    final contactId = contact['id'].toString();
    final hasStories = _userStories.containsKey(contactId) &&
        _userStories[contactId]!.isNotEmpty;

    if (hasStories) {
      Navigator.pushNamed(
        context,
        '/stories-viewer',
        arguments: {
          'stories': _userStories[contactId],
          'initialIndex': 0,
        },
      );
    } else {
      Navigator.pushNamed(context, '/video-call-interface');
    }
  }

  void _handleContactLongPress(Map<String, dynamic> contact) {
    _showContactContextMenu(contact);
  }

  void _showContactContextMenu(Map<String, dynamic> contact) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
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
            Row(
              children: [
                Container(
                  width: 15.w,
                  height: 15.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: ClipOval(
                    child: CustomImageWidget(
                      imageUrl: contact['avatar'] as String? ?? '',
                      width: 15.w,
                      height: 15.w,
                      fit: BoxFit.cover,
                      semanticLabel: contact['semanticLabel'] as String? ??
                          'Contact profile picture',
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact['name'] as String? ?? 'Unknown',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        (contact['isOnline'] as bool? ?? false)
                            ? 'Online'
                            : (contact['lastSeen'] as String? ?? ''),
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'videocam',
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
              title: Text('Start Video Call'),
              subtitle: Text(
                'With real-time translation',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  '/video-call-interface',
                  arguments: {
                    'contact': contact,
                    'realtimeTranslation': true,
                  },
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'chat',
                color: AppTheme.lightTheme.colorScheme.secondary,
                size: 24,
              ),
              title: Text('Send Message'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  '/chat-screen',
                  arguments: {
                    'contact': {
                      'name': contact['name'],
                      'profileImage': contact['avatar'],
                      'semanticLabel': contact['semanticLabel'],
                      'isOnline': contact['isOnline'],
                    },
                  },
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'translate',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              title: Text('Language Preferences'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/language-settings');
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _handleCountrySelectorTap() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CountrySelectionBottomSheet(
        currentCountry: _selectedCountry,
        onCountrySelected: (country, flag) {
          setState(() {
            _selectedCountry = country;
            _selectedCountryFlag = flag;
          });
        },
      ),
    );
  }

  void _handleRecentCallTap(Map<String, dynamic> call) {
    Navigator.pushNamed(context, '/video-call-interface');
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        Navigator.pushNamed(context, '/friends-list');
        break;
      case 2:
        // Navigate to history (not implemented in this screen)
        break;
      case 3:
        Navigator.pushNamed(context, '/language-settings');
        break;
      case 4:
        Navigator.pushNamed(
          context,
          '/user-profile',
          arguments: {'isOwnProfile': true},
        );
        break;
    }
  }

  Future<void> _handleRefresh() async {
    _refreshController.forward();
    await Future.delayed(Duration(milliseconds: 1500));
    _refreshController.reset();

    // Simulate updating connection status and contact status
    setState(() {
      _isConnected = !_isConnected;
      for (var contact in _recentContacts) {
        if ((contact['id'] as int) % 2 == 0) {
          contact['isOnline'] = !(contact['isOnline'] as bool);
        }
      }
    });

    // Reload stories and user profile
    await _loadStories();
    await _loadUserProfile();
  }

  void _handleFloatingActionButtonPressed() {
    Navigator.pushNamed(context, '/contact-selection');
  }

  void _handleReelsQuickAccessTap() {
    Navigator.pushNamed(context, '/reels-feed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'translate',
              color: AppTheme.lightTheme.primaryColor,
              size: 28,
            ),
            SizedBox(width: 2.w),
            Text(
              'Callalo',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.lightTheme.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: ConnectionStatusWidget(
              isConnected: _isConnected,
              translationLanguage: _currentTranslationPair,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppTheme.lightTheme.primaryColor,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.h),

              // Hero Section - Start Video Call Button
              Center(
                child: StartCallButtonWidget(onPressed: _handleStartVideoCall),
              ),

              SizedBox(height: 4.h),

              // Reels Quick Access Button
              ReelsQuickAccessButtonWidget(
                onPressed: _handleReelsQuickAccessTap,
              ),

              SizedBox(height: 3.h),

              // Stories Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Stories',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              StoriesListWidget(),

              SizedBox(height: 3.h),

              // Recent Contacts Section (Stories integrated here)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Contacts',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        '/contact-selection',
                      ),
                      child: Text(
                        'View All',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.lightTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              _recentContacts.isNotEmpty
                  ? Container(
                      height: 25.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        itemCount: _recentContacts.length,
                        itemBuilder: (context, index) {
                          final contact = _recentContacts[index];
                          final contactId = contact['id'].toString();
                          final hasStories =
                              _userStories.containsKey(contactId) &&
                                  _userStories[contactId]!.isNotEmpty;

                          return RecentContactCardWidget(
                            contact: contact,
                            hasStory: hasStories,
                            onTap: () => _handleContactTap(contact),
                            onLongPress: () => _handleContactLongPress(contact),
                          );
                        },
                      ),
                    )
                  : Container(
                      height: 20.h,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomIconWidget(
                              iconName: 'contacts',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 48,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'No contacts yet',
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'Add contacts to start video calls',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

              SizedBox(height: 3.h),

              // Country Selector (replaces Language Settings Card)
              CountrySelectorWidget(
                selectedCountry: _selectedCountry,
                selectedCountryFlag: _selectedCountryFlag,
                onTap: _handleCountrySelectorTap,
              ),

              SizedBox(height: 3.h),

              // Recent Call History Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'Recent Calls',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),

              SizedBox(height: 2.h),

              _recentCalls.isNotEmpty
                  ? ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount:
                          _recentCalls.length > 5 ? 5 : _recentCalls.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: AppTheme.lightTheme.colorScheme.outline,
                        indent: 20.w,
                      ),
                      itemBuilder: (context, index) {
                        final call = _recentCalls[index];
                        return RecentCallItemWidget(
                          call: call,
                          onTap: () => _handleRecentCallTap(call),
                        );
                      },
                    )
                  : Container(
                      height: 15.h,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomIconWidget(
                              iconName: 'history',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 32,
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'No call history',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),

              SizedBox(height: 10.h), // Extra space for bottom navigation
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleFloatingActionButtonPressed,
        backgroundColor: AppTheme.lightTheme.primaryColor,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        child: CustomIconWidget(
          iconName: 'add_call',
          color: AppTheme.lightTheme.colorScheme.onPrimary,
          size: 28,
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentBottomNavIndex,
        onTap: _handleBottomNavTap,
        profileImageUrl: _userProfileImageUrl,
      ),
    );
  }
}
