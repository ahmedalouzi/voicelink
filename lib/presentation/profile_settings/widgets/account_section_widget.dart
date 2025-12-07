import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AccountSectionWidget extends StatelessWidget {
  final Map<String, dynamic> userProfile;
  final Function(Map<String, dynamic>) onProfileUpdated;

  const AccountSectionWidget({
    Key? key,
    required this.userProfile,
    required this.onProfileUpdated,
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
            'Account Information',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 3.h),

          // Profile Picture
          Center(
            child: Stack(
              children: [
                Container(
                  width: 25.w,
                  height: 25.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: CustomImageWidget(
                      imageUrl: userProfile['avatar'] as String? ?? '',
                      width: 25.w,
                      height: 25.w,
                      fit: BoxFit.cover,
                      semanticLabel:
                          userProfile['semanticLabel'] as String? ??
                          'Profile picture',
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.lightTheme.primaryColor,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        width: 2,
                      ),
                    ),
                    child: IconButton(
                      onPressed: () => _showAvatarOptions(context),
                      icon: CustomIconWidget(
                        iconName: 'camera_alt',
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                        size: 16,
                      ),
                      padding: EdgeInsets.all(2.w),
                      constraints: BoxConstraints(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 4.h),

          // Editable Fields
          _buildEditableField(
            context,
            'Display Name',
            userProfile['displayName'] as String? ?? '',
            'display_name',
          ),

          SizedBox(height: 2.h),

          _buildEditableField(
            context,
            'Username',
            '@${userProfile['username'] as String? ?? ''}',
            'username',
          ),

          SizedBox(height: 2.h),

          _buildVerifiedField(
            context,
            'Email',
            userProfile['email'] as String? ?? '',
            userProfile['isEmailVerified'] as bool? ?? false,
            'email',
          ),

          SizedBox(height: 2.h),

          _buildVerifiedField(
            context,
            'Phone',
            userProfile['phone'] as String? ?? '',
            userProfile['isPhoneVerified'] as bool? ?? false,
            'phone',
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField(
    BuildContext context,
    String label,
    String value,
    String fieldKey,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        InkWell(
          onTap: () => _editField(context, label, value, fieldKey),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? 'Not set' : value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          value.isEmpty
                              ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                              : AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                ),
                CustomIconWidget(
                  iconName: 'edit',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedField(
    BuildContext context,
    String label,
    String value,
    bool isVerified,
    String fieldKey,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isVerified) ...[
              SizedBox(width: 1.w),
              CustomIconWidget(
                iconName: 'verified',
                color: Colors.green,
                size: 14,
              ),
              SizedBox(width: 1.w),
              Text(
                'Verified',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 1.h),
        InkWell(
          onTap: () => _editField(context, label, value, fieldKey),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? 'Not set' : value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          value.isEmpty
                              ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                              : AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                ),
                CustomIconWidget(
                  iconName: 'edit',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        if (!isVerified && value.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: TextButton(
              onPressed: () => _verifyField(context, fieldKey),
              child: Text(
                'Verify $label',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _editField(
    BuildContext context,
    String label,
    String currentValue,
    String fieldKey,
  ) {
    final controller = TextEditingController(
      text:
          fieldKey == 'username'
              ? currentValue.replaceFirst('@', '')
              : currentValue,
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit $label'),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                hintText:
                    fieldKey == 'username'
                        ? 'Enter username without @'
                        : 'Enter $label',
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  fieldKey == 'email'
                      ? TextInputType.emailAddress
                      : fieldKey == 'phone'
                      ? TextInputType.phone
                      : TextInputType.text,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final newValue = controller.text.trim();
                  if (newValue.isNotEmpty) {
                    final updatedValue =
                        fieldKey == 'username' ? '@$newValue' : newValue;
                    final updates = <String, dynamic>{};

                    if (fieldKey == 'display_name') {
                      updates['displayName'] = updatedValue;
                    } else if (fieldKey == 'username') {
                      updates['username'] = updatedValue;
                    } else if (fieldKey == 'email') {
                      updates['email'] = newValue;
                      updates['isEmailVerified'] = false; // Reset verification
                    } else if (fieldKey == 'phone') {
                      updates['phone'] = newValue;
                      updates['isPhoneVerified'] = false; // Reset verification
                    }

                    onProfileUpdated(updates);
                  }
                  Navigator.pop(context);
                },
                child: Text('Save'),
              ),
            ],
          ),
    );
  }

  void _verifyField(BuildContext context, String fieldKey) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Verify ${fieldKey == 'email' ? 'Email' : 'Phone'}'),
            content: Text(
              fieldKey == 'email'
                  ? 'We will send a verification link to your email address.'
                  : 'We will send a verification code to your phone number.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Simulate verification process
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        fieldKey == 'email'
                            ? 'Verification email sent!'
                            : 'Verification code sent!',
                      ),
                      backgroundColor: AppTheme.lightTheme.primaryColor,
                    ),
                  );
                },
                child: Text('Send Verification'),
              ),
            ],
          ),
    );
  }

  void _showAvatarOptions(BuildContext context) {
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
                  'Change Profile Picture',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'camera_alt',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 24,
                  ),
                  title: Text('Take Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    // Handle camera capture
                  },
                ),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'photo',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                  title: Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    // Handle gallery selection
                  },
                ),
                if (userProfile['avatar'] != null &&
                    (userProfile['avatar'] as String).isNotEmpty)
                  ListTile(
                    leading: CustomIconWidget(
                      iconName: 'delete',
                      color: Colors.red,
                      size: 24,
                    ),
                    title: Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onProfileUpdated({'avatar': ''});
                    },
                  ),
                SizedBox(height: 2.h),
              ],
            ),
          ),
    );
  }
}
