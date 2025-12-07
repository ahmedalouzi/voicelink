import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class BottomNavigationWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String? profileImageUrl;

  const BottomNavigationWidget({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    this.profileImageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      selectedItemColor: AppTheme.lightTheme.primaryColor,
      unselectedItemColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
      elevation: 8,
      items: [
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'home',
            color: currentIndex == 0
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'contacts',
            color: currentIndex == 1
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Contacts',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'history',
            color: currentIndex == 2
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'settings',
            color: currentIndex == 3
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24,
          ),
          label: 'Settings',
        ),
        BottomNavigationBarItem(
          icon: _buildProfileIcon(),
          label: 'Profile',
        ),
      ],
    );
  }

  Widget _buildProfileIcon() {
    if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: currentIndex == 4
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            width: 2,
          ),
        ),
        child: ClipOval(
          child: CustomImageWidget(
            imageUrl: profileImageUrl!,
            width: 28,
            height: 28,
            fit: BoxFit.cover,
            semanticLabel: 'User profile picture',
          ),
        ),
      );
    }

    // Fallback to icon if no profile picture
    return CustomIconWidget(
      iconName: 'person',
      color: currentIndex == 4
          ? AppTheme.lightTheme.primaryColor
          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
      size: 24,
    );
  }
}
