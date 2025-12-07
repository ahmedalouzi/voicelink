import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PhotoSelectionWidget extends StatelessWidget {
  final String? selectedImagePath;
  final Function(String?) onImageSelected;
  final ImagePicker imagePicker;

  const PhotoSelectionWidget({
    Key? key,
    required this.selectedImagePath,
    required this.onImageSelected,
    required this.imagePicker,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          SizedBox(height: 4.h),

          // Profile Image Display
          GestureDetector(
            onTap: () => _showImageSourceBottomSheet(context),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.lightTheme.primaryColor,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTheme.primaryColor.withAlpha(51),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child:
                    selectedImagePath != null
                        ? Image.file(
                          File(selectedImagePath!),
                          fit: BoxFit.cover,
                        )
                        : Container(
                          color: AppTheme.lightTheme.colorScheme.surface,
                          child: Icon(
                            Icons.person,
                            size: 20.w,
                            color:
                                AppTheme
                                    .lightTheme
                                    .colorScheme
                                    .onSurfaceVariant,
                          ),
                        ),
              ),
            ),
          ),

          SizedBox(height: 3.h),

          // Add Photo Button
          if (selectedImagePath == null)
            OutlinedButton.icon(
              onPressed: () => _showImageSourceBottomSheet(context),
              icon: Icon(Icons.camera_alt),
              label: Text('Add Profile Photo'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showImageSourceBottomSheet(context),
                  icon: Icon(Icons.edit),
                  label: Text('Change Photo'),
                ),
                SizedBox(width: 4.w),
                OutlinedButton.icon(
                  onPressed: () => onImageSelected(null),
                  icon: Icon(Icons.delete_outline),
                  label: Text('Remove'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.lightTheme.colorScheme.error,
                    side: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),

          SizedBox(height: 4.h),

          // Guidelines Card
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withAlpha(51),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 6.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Photo Tips',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildTipItem(
                  context: context,
                  icon: Icons.face,
                  text: 'Show your face clearly',
                ),
                _buildTipItem(
                  context: context,
                  icon: Icons.wb_sunny_outlined,
                  text: 'Use good lighting',
                ),
                _buildTipItem(
                  context: context,
                  icon: Icons.photo_camera,
                  text: 'Choose a recent photo',
                ),
                _buildTipItem(
                  context: context,
                  icon: Icons.person_outline,
                  text: 'Be yourself and smile!',
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Skip Note
          Container(
            padding: EdgeInsets.all(3.w),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'You can skip this step and add a photo later in your profile settings.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem({
    required BuildContext context,
    required IconData icon,
    required String text,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.lightTheme.primaryColor, size: 4.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceBottomSheet(BuildContext context) {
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
                  'Select Photo Source',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 3.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSourceOption(
                      context: context,
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      onTap: () => _pickImage(context, ImageSource.camera),
                    ),
                    _buildSourceOption(
                      context: context,
                      icon: Icons.photo_library,
                      label: 'Gallery',
                      onTap: () => _pickImage(context, ImageSource.gallery),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
              ],
            ),
          ),
    );
  }

  Widget _buildSourceOption({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 35.w,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 15.w,
              height: 15.w,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppTheme.lightTheme.primaryColor,
                size: 8.w,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    Navigator.pop(context); // Close bottom sheet

    try {
      // Request permissions
      bool hasPermission = false;

      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        hasPermission = cameraStatus.isGranted;
      } else {
        final storageStatus = await Permission.storage.request();
        hasPermission = storageStatus.isGranted;
      }

      if (!hasPermission) {
        _showPermissionDialog(context, source);
        return;
      }

      final XFile? image = await imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        onImageSelected(image.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select image: $e'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
    }
  }

  void _showPermissionDialog(BuildContext context, ImageSource source) {
    final String permissionType =
        source == ImageSource.camera ? 'Camera' : 'Storage';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Permission Required'),
            content: Text(
              '$permissionType permission is required to select photos. Please enable it in your device settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  openAppSettings();
                },
                child: Text('Settings'),
              ),
            ],
          ),
    );
  }
}
