import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:story_view/story_view.dart';

import '../../core/app_export.dart';
import '../../models/user_story_model.dart';
import '../../services/stories_service.dart';
import '../../widgets/custom_image_widget.dart';

class StoriesViewerScreen extends StatefulWidget {
  final List<UserStory> stories;
  final int initialIndex;

  const StoriesViewerScreen({
    Key? key,
    required this.stories,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<StoriesViewerScreen> createState() => _StoriesViewerScreenState();
}

class _StoriesViewerScreenState extends State<StoriesViewerScreen> {
  final StoryController _storyController = StoryController();
  final StoriesService _storiesService = StoriesService();
  late int _currentStoryIndex;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentStoryIndex = widget.initialIndex;
    _markCurrentStoryAsViewed();
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _markCurrentStoryAsViewed() async {
    if (_currentStoryIndex < widget.stories.length) {
      final story = widget.stories[_currentStoryIndex];
      final currentUserId = await _getCurrentUserId();
      if (currentUserId != null && currentUserId != story.userId) {
        await _storiesService.markStoryAsViewed(story.id, currentUserId);
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<String?> _getCurrentUserId() async {
    try {
      final user = _storiesService.getCurrentUserId();
      return user;
    } catch (e) {
      return null;
    }
  }

  void _onStoryComplete() {
    if (_currentStoryIndex < widget.stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
        _isLoading = true;
      });
      _markCurrentStoryAsViewed();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _currentStoryIndex >= widget.stories.length) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    final currentStory = widget.stories[_currentStoryIndex];
    final storyItems = <StoryItem>[];

    // Add story items
    for (final story in widget.stories) {
      if (story.mediaType == 'image') {
        storyItems.add(
          StoryItem.pageImage(
            url: story.mediaUrl,
            controller: _storyController,
            caption: story.caption != null
                ? Text(
                    story.caption!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      backgroundColor: Colors.black54,
                    ),
                  )
                : null,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          StoryView(
            storyItems: storyItems,
            controller: _storyController,
            onComplete: _onStoryComplete,
            onVerticalSwipeComplete: (direction) {
              if (direction == Direction.down) {
                Navigator.pop(context);
              }
            },
            progressPosition: ProgressPosition.top,
            repeat: false,
            inline: false,
          ),

          // Header with user info
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipOval(
                      child: currentStory.userAvatar != null
                          ? CustomImageWidget(
                              imageUrl: currentStory.userAvatar!,
                              width: 10.w,
                              height: 10.w,
                              fit: BoxFit.cover,
                              semanticLabel:
                                  '${currentStory.userName} profile picture',
                            )
                          : Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 5.w,
                            ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentStory.userName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _getTimeAgo(currentStory.createdAt),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
