import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/user_story_model.dart';
import '../../../services/stories_service.dart';
import '../../stories_viewer/stories_viewer_screen.dart';

class StoriesListWidget extends StatefulWidget {
  const StoriesListWidget({Key? key}) : super(key: key);

  @override
  State<StoriesListWidget> createState() => _StoriesListWidgetState();
}

class _StoriesListWidgetState extends State<StoriesListWidget> {
  final StoriesService _storiesService = StoriesService();
  Map<String, List<UserStory>> _groupedStories = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final stories = await _storiesService.fetchActiveStories();

      setState(() {
        _groupedStories = stories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load stories';
        _isLoading = false;
      });
    }
  }

  void _openStoryViewer(String userId) {
    final userStories = _groupedStories[userId];
    if (userStories != null && userStories.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StoriesViewerScreen(
            stories: userStories,
            initialIndex: 0,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 25.h,
        child: Center(
          child: CircularProgressIndicator(
            color: AppTheme.lightTheme.primaryColor,
          ),
        ),
      );
    }

    if (_error != null) {
      return Container(
        height: 15.h,
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 1.h),
              TextButton(
                onPressed: _loadStories,
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_groupedStories.isEmpty) {
      return Container(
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
                iconName: 'photo_library',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 32,
              ),
              SizedBox(height: 1.h),
              Text(
                'No stories available',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 25.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _groupedStories.length,
        itemBuilder: (context, index) {
          final userId = _groupedStories.keys.elementAt(index);
          final userStories = _groupedStories[userId]!;
          final firstStory = userStories.first;

          return GestureDetector(
            onTap: () => _openStoryViewer(userId),
            child: Container(
              width: 20.w,
              margin: EdgeInsets.only(right: 3.w),
              child: Column(
                children: [
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.lightTheme.primaryColor,
                          AppTheme.lightTheme.colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: EdgeInsets.all(2),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightTheme.scaffoldBackgroundColor,
                      ),
                      padding: EdgeInsets.all(2),
                      child: ClipOval(
                        child: firstStory.userAvatar != null
                            ? CustomImageWidget(
                                imageUrl: firstStory.userAvatar!,
                                width: 20.w,
                                height: 20.w,
                                fit: BoxFit.cover,
                                semanticLabel: '${firstStory.userName} story',
                              )
                            : Container(
                                color: AppTheme.lightTheme.colorScheme.surface,
                                child: Icon(
                                  Icons.person,
                                  size: 8.w,
                                  color:
                                      AppTheme.lightTheme.colorScheme.onSurface,
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    firstStory.userName.split(' ').first,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
