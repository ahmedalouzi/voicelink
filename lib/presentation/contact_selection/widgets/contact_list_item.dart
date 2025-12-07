import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ContactListItem extends StatelessWidget {
  final Map<String, dynamic> contact;
  final VoidCallback onTap;
  final VoidCallback onVideoCall;
  final VoidCallback onVoiceCall;
  final VoidCallback onEditLanguage;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback onBlock;
  final VoidCallback? onChatTap;

  const ContactListItem({
    Key? key,
    required this.contact,
    required this.onTap,
    required this.onVideoCall,
    required this.onVoiceCall,
    required this.onEditLanguage,
    required this.onEdit,
    required this.onRemove,
    required this.onBlock,
    this.onChatTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isOnline = contact['isOnline'] ?? false;
    final String name = contact['name'] ?? '';
    final String phoneNumber = contact['phoneNumber'] ?? '';
    final String preferredLanguage = contact['preferredLanguage'] ?? 'EN';
    final String profileImage = contact['profileImage'] ?? '';
    final String semanticLabel = contact['semanticLabel'] ?? '';

    return Slidable(
      key: ValueKey(contact['id']),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onVideoCall(),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icons.videocam,
            label: 'Video',
            borderRadius: BorderRadius.circular(8),
          ),
          SlidableAction(
            onPressed: (_) => onVoiceCall(),
            backgroundColor: AppTheme.successColor(true),
            foregroundColor: Colors.white,
            icon: Icons.call,
            label: 'Call',
            borderRadius: BorderRadius.circular(8),
          ),
          SlidableAction(
            onPressed: (_) => onEditLanguage(),
            backgroundColor: AppTheme.warningColor(true),
            foregroundColor: Colors.white,
            icon: Icons.language,
            label: 'Language',
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showContextMenu(context),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            children: [
              // Profile Image with Online Status
              Stack(
                children: [
                  Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    child: ClipOval(
                      child: profileImage.isNotEmpty
                          ? CustomImageWidget(
                              imageUrl: profileImage,
                              width: 12.w,
                              height: 12.w,
                              fit: BoxFit.cover,
                              semanticLabel: semanticLabel,
                            )
                          : Container(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              child: Center(
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  if (isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 3.w,
                        height: 3.w,
                        decoration: BoxDecoration(
                          color: AppTheme.successColor(true),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(width: 3.w),
              // Contact Information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      phoneNumber,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Language Flag
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  preferredLanguage,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              SizedBox(width: 2.w),
              // Chat Icon Button
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: onChatTap ??
                      () {
                        Navigator.pushNamed(
                          context,
                          '/chat-screen',
                          arguments: {'contact': contact},
                        );
                      },
                  icon: CustomIconWidget(
                    iconName: 'chat_bubble',
                    color: Colors.white,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              contact['name'] ?? '',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 2.h),
            _buildContextMenuItem(
              context,
              icon: Icons.edit,
              title: 'Edit Contact',
              onTap: () {
                Navigator.pop(context);
                onEdit();
              },
            ),
            _buildContextMenuItem(
              context,
              icon: Icons.language,
              title: 'Set Language Preference',
              onTap: () {
                Navigator.pop(context);
                onEditLanguage();
              },
            ),
            _buildContextMenuItem(
              context,
              icon: Icons.delete_outline,
              title: 'Remove Contact',
              color: AppTheme.lightTheme.colorScheme.error,
              onTap: () {
                Navigator.pop(context);
                onRemove();
              },
            ),
            _buildContextMenuItem(
              context,
              icon: Icons.block,
              title: 'Block Contact',
              color: AppTheme.lightTheme.colorScheme.error,
              onTap: () {
                Navigator.pop(context);
                onBlock();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildContextMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon.codePoint.toString(),
        color: color ?? AppTheme.lightTheme.colorScheme.onSurface,
        size: 24,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: color,
            ),
      ),
      onTap: onTap,
    );
  }
}
