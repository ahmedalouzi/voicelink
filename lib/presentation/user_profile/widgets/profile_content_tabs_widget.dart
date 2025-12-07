import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProfileContentTabsWidget extends StatelessWidget {
  final TabController tabController;
  final List<Map<String, dynamic>> recentCalls;
  final List<Map<String, dynamic>> achievements;
  final bool isOwnProfile;

  const ProfileContentTabsWidget({
    Key? key,
    required this.tabController,
    required this.recentCalls,
    required this.achievements,
    required this.isOwnProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Container(
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
              ),
            ),
          ),
          child: TabBar(
            controller: tabController,
            indicatorColor: AppTheme.lightTheme.primaryColor,
            labelColor: AppTheme.lightTheme.primaryColor,
            unselectedLabelColor:
                AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            indicatorWeight: 3,
            tabs: [
              Tab(
                icon: CustomIconWidget(
                  iconName: 'call',
                  color:
                      tabController.index == 0
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                text: 'Calls',
              ),
              Tab(
                icon: CustomIconWidget(
                  iconName: 'star',
                  color:
                      tabController.index == 1
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                text: 'Achievements',
              ),
              Tab(
                icon: CustomIconWidget(
                  iconName: 'info',
                  color:
                      tabController.index == 2
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                text: 'About',
              ),
            ],
          ),
        ),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              _buildCallsTab(),
              _buildAchievementsTab(),
              _buildAboutTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCallsTab() {
    if (recentCalls.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'call',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No calls yet',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(4.w),
      itemCount: recentCalls.length,
      separatorBuilder: (context, index) => SizedBox(height: 2.h),
      itemBuilder: (context, index) {
        final call = recentCalls[index];
        return Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline,
                  ),
                ),
                child: ClipOval(
                  child: CustomImageWidget(
                    imageUrl: call['avatar'] as String? ?? '',
                    width: 12.w,
                    height: 12.w,
                    fit: BoxFit.cover,
                    semanticLabel:
                        call['semanticLabel'] as String? ?? 'Call participant',
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      call['participantName'] as String? ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        ...((call['languages'] as List<String>? ?? []).map(
                          (lang) => Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 1.5.w,
                              vertical: 0.5.h,
                            ),
                            margin: EdgeInsets.only(right: 1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.primaryColor.withAlpha(
                                26,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              lang,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: AppTheme.lightTheme.primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    call['duration'] as String? ?? '0:00',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    call['timestamp'] as String? ?? '',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAchievementsTab() {
    if (achievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'star',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No achievements yet',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 3.w,
        mainAxisSpacing: 2.h,
        childAspectRatio: 1.2,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final achievement = achievements[index];
        return Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (achievement['color'] as Color? ?? Colors.blue)
                      .withAlpha(26),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: achievement['icon'] as String? ?? 'star',
                    color: achievement['color'] as Color? ?? Colors.blue,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                achievement['title'] as String? ?? 'Achievement',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.sp),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.h),
              Text(
                achievement['description'] as String? ?? '',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAboutTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AboutSection(
            title: 'About Callalo',
            content:
                'Connect with people from around the world through real-time video calls with built-in translation support.',
          ),
          SizedBox(height: 3.h),
          _AboutSection(
            title: 'How it works',
            content:
                '1. Start a call\n2. Connect with someone new\n3. Communicate in your language\n4. Make friends globally',
          ),
          SizedBox(height: 3.h),
          _AboutSection(
            title: 'Safety & Privacy',
            content:
                'Your privacy is important to us. All calls are secure and we never store personal conversations.',
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  final String title;
  final String content;

  const _AboutSection({Key? key, required this.title, required this.content})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 1.h),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
