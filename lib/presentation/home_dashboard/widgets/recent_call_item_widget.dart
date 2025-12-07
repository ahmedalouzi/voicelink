import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RecentCallItemWidget extends StatelessWidget {
  final Map<String, dynamic> call;
  final VoidCallback onTap;

  const RecentCallItemWidget({
    Key? key,
    required this.call,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String participantName =
        call['participantName'] as String? ?? 'Unknown';
    final String duration = call['duration'] as String? ?? '0:00';
    final String fromLanguage = call['fromLanguage'] as String? ?? 'EN';
    final String toLanguage = call['toLanguage'] as String? ?? 'ES';
    final String timestamp = call['timestamp'] as String? ?? '';
    final String avatar = call['avatar'] as String? ?? '';
    final String semanticLabel =
        call['semanticLabel'] as String? ?? 'Contact profile picture';
    final bool isIncoming = call['isIncoming'] as bool? ?? true;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 13.w,
              height: 13.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
                    AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1),
                  ],
                ),
                border: Border.all(
                  color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              padding: EdgeInsets.all(0.5.w),
              child: ClipOval(
                child: CustomImageWidget(
                  imageUrl: avatar,
                  width: 13.w,
                  height: 13.w,
                  fit: BoxFit.cover,
                  semanticLabel: semanticLabel,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: isIncoming ? 'call_received' : 'call_made',
                        color: isIncoming
                            ? AppTheme.successColor(true)
                            : AppTheme.lightTheme.primaryColor,
                        size: 16,
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Text(
                          participantName,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Text(
                        '$fromLanguage → $toLanguage',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                      Text(
                        ' • ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                      Text(
                        duration,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timestamp,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
                SizedBox(height: 1.h),
                CustomIconWidget(
                  iconName: 'videocam',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
