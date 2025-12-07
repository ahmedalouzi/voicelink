import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/user_story_model.dart';
import '../../services/stories_service.dart';
import './widgets/friend_action_buttons_widget.dart';
import './widgets/friend_list_item_widget.dart';
import './widgets/story_item_widget.dart';

class FriendsList extends StatefulWidget {
  const FriendsList({Key? key}) : super(key: key);

  @override
  State<FriendsList> createState() => _FriendsListState();
}

class _FriendsListState extends State<FriendsList>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final StoriesService _storiesService = StoriesService();
  Map<String, List<UserStory>> _userStories = {};
  bool _isLoadingStories = true;

  // Mock friends data
  final List<Map<String, dynamic>> _friends = [
    {
      "id": 1,
      "name": "Maria Rodriguez",
      "avatar": "https://images.unsplash.com/photo-1706565029882-6f25f1d9af65",
      "semanticLabel":
          "Professional headshot of a Hispanic woman with long dark hair wearing a white blazer",
      "isOnline": true,
      "lastSeen": "Online",
      "mutualFriends": 12,
    },
    {
      "id": 2,
      "name": "Chen Wei",
      "avatar": "https://images.unsplash.com/photo-1687256457585-3608dfa736c5",
      "semanticLabel":
          "Portrait of an Asian man with short black hair wearing a dark suit and tie",
      "isOnline": false,
      "lastSeen": "1 hour ago",
      "mutualFriends": 8,
    },
    {
      "id": 3,
      "name": "Ahmed Hassan",
      "avatar": "https://images.unsplash.com/photo-1633367583895-08545d733dfe",
      "semanticLabel":
          "Professional photo of a Middle Eastern man with beard wearing a navy blue shirt",
      "isOnline": true,
      "lastSeen": "Online",
      "mutualFriends": 15,
    },
    {
      "id": 4,
      "name": "Sophie Martin",
      "avatar": "https://images.unsplash.com/photo-1684306474841-e4f1aaf391d2",
      "semanticLabel":
          "Portrait of a young European woman with blonde hair wearing a light blue top",
      "isOnline": false,
      "lastSeen": "3 hours ago",
      "mutualFriends": 6,
    },
    {
      "id": 5,
      "name": "Raj Patel",
      "avatar": "https://images.unsplash.com/photo-1584345735332-2d01205eeb9c",
      "semanticLabel":
          "Professional headshot of an Indian man with short dark hair wearing a white shirt",
      "isOnline": true,
      "lastSeen": "Online",
      "mutualFriends": 20,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStories() async {
    try {
      final stories = await _storiesService.fetchActiveStories();
      setState(() {
        _userStories = stories;
        _isLoadingStories = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingStories = false;
      });
    }
  }

  void _handleStoryTap(Map<String, dynamic> friend) {
    final friendId = friend['id'].toString();
    final hasStories = _userStories.containsKey(friendId) &&
        _userStories[friendId]!.isNotEmpty;

    if (hasStories) {
      Navigator.pushNamed(
        context,
        '/stories-viewer',
        arguments: {
          'stories': _userStories[friendId],
          'initialIndex': 0,
        },
      );
    }
  }

  void _handleVideoCall(Map<String, dynamic> friend) {
    Navigator.pushNamed(
      context,
      '/video-call-interface',
      arguments: {
        'contact': friend,
        'callType': 'video',
        'realtimeTranslation': true,
      },
    );
  }

  void _handleVoiceCall(Map<String, dynamic> friend) {
    Navigator.pushNamed(
      context,
      '/video-call-interface',
      arguments: {
        'contact': friend,
        'callType': 'voice',
        'realtimeTranslation': true,
      },
    );
  }

  void _handleMessage(Map<String, dynamic> friend) {
    Navigator.pushNamed(
      context,
      '/chat-screen',
      arguments: {
        'contact': {
          'name': friend['name'],
          'profileImage': friend['avatar'],
          'semanticLabel': friend['semanticLabel'],
          'isOnline': friend['isOnline'],
        },
      },
    );
  }

  void _openFriendSearch() async {
    final selectedFriend = await showSearch<Map<String, dynamic>?>(
      context: context,
      delegate: FriendSearchDelegate(friends: _friends),
    );

    if (selectedFriend != null) {
      _showFriendActions(selectedFriend);
    }
  }

  void _showFriendActions(Map<String, dynamic> friend) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                friend['name'] as String,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              SizedBox(height: 1.h),
              FriendActionButtonsWidget(
                onVideoCall: () {
                  Navigator.pop(context);
                  _handleVideoCall(friend);
                },
                onVoiceCall: () {
                  Navigator.pop(context);
                  _handleVoiceCall(friend);
                },
                onMessage: () {
                  Navigator.pop(context);
                  _handleMessage(friend);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddFriendSheet() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final languageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 6.w,
            right: 6.w,
            bottom: MediaQuery.of(context).viewInsets.bottom + 3.h,
            top: 3.h,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add a new friend',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                SizedBox(height: 2.h),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 1.5.h),
                TextFormField(
                  controller: languageController,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Language',
                    prefixIcon: Icon(Icons.translate),
                  ),
                ),
                SizedBox(height: 2.5.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${nameController.text.trim()} added to your friend list (demo).',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        title: Text(
          'Friends',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        actions: [
          IconButton(
            onPressed: _openFriendSearch,
            icon: CustomIconWidget(
              iconName: 'search',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
          IconButton(
            onPressed: _showAddFriendSheet,
            icon: CustomIconWidget(
              iconName: 'person_add',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
          ),
          SizedBox(width: 2.w),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.lightTheme.primaryColor,
          labelColor: AppTheme.lightTheme.primaryColor,
          unselectedLabelColor:
              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          labelStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          tabs: const [
            Tab(text: 'For you'),
            Tab(text: 'Following'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Stories Section
          Container(
            height: 12.h,
            padding: EdgeInsets.symmetric(vertical: 1.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  width: 0.5,
                ),
              ),
            ),
            child: _isLoadingStories
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    itemCount: _friends.length,
                    itemBuilder: (context, index) {
                      final friend = _friends[index];
                      final friendId = friend['id'].toString();
                      final hasStories = _userStories.containsKey(friendId) &&
                          _userStories[friendId]!.isNotEmpty;

                      return StoryItemWidget(
                        friend: friend,
                        hasStory: hasStories,
                        onTap: () => _handleStoryTap(friend),
                      );
                    },
                  ),
          ),

          // Friends List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // For You Tab
                ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  itemCount: _friends.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: AppTheme.lightTheme.colorScheme.outline,
                    indent: 22.w,
                  ),
                  itemBuilder: (context, index) {
                    final friend = _friends[index];
                    return FriendListItemWidget(
                      friend: friend,
                      actionButtons: FriendActionButtonsWidget(
                        onVideoCall: () => _handleVideoCall(friend),
                        onVoiceCall: () => _handleVoiceCall(friend),
                        onMessage: () => _handleMessage(friend),
                      ),
                    );
                  },
                ),

                // Following Tab
                ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  itemCount: _friends.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: AppTheme.lightTheme.colorScheme.outline,
                    indent: 22.w,
                  ),
                  itemBuilder: (context, index) {
                    final friend = _friends[index];
                    return FriendListItemWidget(
                      friend: friend,
                      actionButtons: FriendActionButtonsWidget(
                        onVideoCall: () => _handleVideoCall(friend),
                        onVoiceCall: () => _handleVoiceCall(friend),
                        onMessage: () => _handleMessage(friend),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FriendSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  FriendSearchDelegate({
    required List<Map<String, dynamic>> friends,
  }) : _friends = friends;

  final List<Map<String, dynamic>> _friends;

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = _filterFriends(query);
    if (results.isEmpty) {
      return const Center(child: Text('No friends found'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final friend = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(friend['avatar'] as String),
          ),
          title: Text(friend['name'] as String),
          subtitle: Text(friend['lastSeen'] as String),
          onTap: () => close(context, friend),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final results = _filterFriends(query);
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final friend = results[index];
        return ListTile(
          title: Text(friend['name'] as String),
          subtitle: Text(friend['lastSeen'] as String),
          onTap: () {
            query = friend['name'] as String;
            showResults(context);
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _filterFriends(String input) {
    if (input.isEmpty) return _friends;
    final lower = input.toLowerCase();
    return _friends
        .where((friend) =>
            (friend['name'] as String).toLowerCase().contains(lower))
        .toList();
  }
}
