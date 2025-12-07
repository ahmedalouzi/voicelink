import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class AdvancedSettingsWidget extends StatelessWidget {
  final String username;
  final Function(String) onUsernameChanged;
  final VoidCallback onAccountDeactivated;

  const AdvancedSettingsWidget({
    Key? key,
    required this.username,
    required this.onUsernameChanged,
    required this.onAccountDeactivated,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Settings',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 3.h),

          // Username Change
          _buildSettingTile(
            context,
            'Change Username',
            'Update your unique username (limited to 3 changes per year)',
            Icons.edit,
            () => _showUsernameDialog(context),
          ),

          // Profile URL Customization
          _buildSettingTile(
            context,
            'Custom Profile URL',
            'Create a personalized link for your profile',
            Icons.link,
            () => _showProfileUrlDialog(context),
          ),

          // API Access
          _buildSettingTile(
            context,
            'API Access',
            'Manage third-party integrations and API keys',
            Icons.api,
            () => _showApiAccessDialog(context),
          ),

          // Blocked Users
          _buildSettingTile(
            context,
            'Blocked Users',
            'Manage your blocked users list',
            Icons.block,
            () => _showBlockedUsersDialog(context),
          ),

          SizedBox(height: 3.h),

          // Danger Zone
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withAlpha(77)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red, size: 20),
                    SizedBox(width: 2.w),
                    Text(
                      'Danger Zone',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                _buildDangerousAction(
                  context,
                  'Deactivate Account',
                  'Temporarily deactivate your account (can be reactivated within 30 days)',
                  Icons.pause_circle,
                  onAccountDeactivated,
                ),

                SizedBox(height: 1.h),

                _buildDangerousAction(
                  context,
                  'Delete Account Permanently',
                  'Permanently delete your account and all associated data',
                  Icons.delete_forever,
                  () => _showPermanentDeleteDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppTheme.lightTheme.primaryColor,
                size: 20,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 2.w),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerousAction(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
        child: Row(
          children: [
            Icon(icon, color: Colors.red, size: 20),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red.withAlpha(204),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 2.w),
            Icon(Icons.arrow_forward_ios, color: Colors.red, size: 16),
          ],
        ),
      ),
    );
  }

  void _showUsernameDialog(BuildContext context) {
    final controller = TextEditingController(text: username);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Change Username'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: 'New Username',
                    hintText: 'Enter new username',
                    prefixText: '@',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 2.h),
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 16),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Text(
                          'You can only change your username 3 times per year.',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final newUsername = controller.text.trim();
                  if (newUsername.isNotEmpty && newUsername != username) {
                    onUsernameChanged(newUsername);
                  }
                  Navigator.pop(context);
                },
                child: Text('Change'),
              ),
            ],
          ),
    );
  }

  void _showProfileUrlDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Custom Profile URL'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Custom URL',
                    hintText: 'your-custom-name',
                    prefixText: 'callalo.com/profile/',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Create a personalized link that\'s easy to share with others.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Handle custom URL setup
                },
                child: Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showApiAccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('API Access'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Manage third-party applications and integrations.'),
                SizedBox(height: 2.h),
                ListTile(
                  leading: Icon(Icons.key),
                  title: Text('Generate API Key'),
                  subtitle: Text('Create a new API key for developers'),
                  onTap: () {
                    // Generate API key
                  },
                ),
                ListTile(
                  leading: Icon(Icons.apps),
                  title: Text('Connected Apps'),
                  subtitle: Text('Manage connected applications'),
                  onTap: () {
                    // Show connected apps
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showBlockedUsersDialog(BuildContext context) {
    // Mock blocked users data
    final List<Map<String, String>> blockedUsers = [
      {'name': 'Blocked User 1', 'username': '@blocked1'},
      {'name': 'Blocked User 2', 'username': '@blocked2'},
    ];

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Blocked Users'),
            content: Container(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (blockedUsers.isEmpty)
                    Text('No blocked users')
                  else
                    ...blockedUsers
                        .map(
                          (user) => ListTile(
                            leading: CircleAvatar(child: Icon(Icons.person)),
                            title: Text(user['name']!),
                            subtitle: Text(user['username']!),
                            trailing: TextButton(
                              onPressed: () {
                                // Unblock user
                              },
                              child: Text(
                                'Unblock',
                                style: TextStyle(
                                  color: AppTheme.lightTheme.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showPermanentDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Delete Account Permanently',
              style: TextStyle(color: Colors.red),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'This action cannot be undone. Your account and all associated data will be permanently deleted.',
                ),
                SizedBox(height: 2.h),
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning, color: Colors.red, size: 16),
                          SizedBox(width: 1.w),
                          Text(
                            'This will delete:',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        '• All profile information\n'
                        '• Call history and recordings\n'
                        '• Contacts and connections\n'
                        '• Language preferences\n'
                        '• All achievements and statistics',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Handle permanent deletion
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Account deletion has been scheduled.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text('Delete Permanently'),
              ),
            ],
          ),
    );
  }
}
