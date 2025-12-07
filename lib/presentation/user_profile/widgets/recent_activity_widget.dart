import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RecentActivityWidget extends StatelessWidget {
  final List<Map<String, dynamic>> callHistory;
  final VoidCallback onViewAll;

  const RecentActivityWidget({
    Key? key,
    required this.callHistory,
    required this.onViewAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.history,
                    color: AppTheme.lightTheme.primaryColor,
                    size: 6.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              if (callHistory.isNotEmpty)
                TextButton(
                  onPressed: onViewAll,
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: AppTheme.lightTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          
          SizedBox(height: 2.h),
          
          if (callHistory.isEmpty)
            _buildEmptyState(context)
          else
            Column(
              children: callHistory
                  .take(5) // Show only first 5 items
                  .map((call) => _buildCallHistoryItem(context, call))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Icon(
            Icons.call_outlined,
            size: 15.w,
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: 2.h),
          Text(
            'No recent activity',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Your call history and achievements will appear here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCallHistoryItem(BuildContext context, Map<String, dynamic> call) {
    // Determine if this is an incoming or outgoing call
    // This would need proper user ID comparison in real implementation
    final bool isIncoming = call['caller_id'] != call['receiver_id']; // Placeholder logic
    final String otherUserName = isIncoming 
        ? (call['caller']?['full_name'] ?? 'Unknown User')
        : (call['receiver']?['full_name'] ?? 'Unknown User');
    final Map<String, dynamic>? caller = call['caller'] as Map<String, dynamic>?;
    final Map<String, dynamic>? receiver = call['receiver'] as Map<String, dynamic>?;
    final String? avatarUrl;
    if (isIncoming) {
      avatarUrl = caller?['avatar_url'] as String?;
    } else {
      avatarUrl = receiver?['avatar_url'] as String?;
    }
    
    final duration = call['duration_minutes'] ?? 0;
    final rating = call['translation_quality_rating'];
    final fromLanguage = call['from_language'] ?? '';
    final toLanguage = call['to_language'] ?? '';
    
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // User Avatar
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
                width: 1,
              ),
            ),
            child: ClipOval(
              child: avatarUrl != null
                  ? CustomImageWidget(
                      imageUrl: avatarUrl,
                      width: 12.w,
                      height: 12.w,
                      fit: BoxFit.cover,
                      semanticLabel: 'Profile picture of $otherUserName',
                    )
                  : Container(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      child: Icon(
                        Icons.person,
                        size: 6.w,
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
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
                    Icon(
                      isIncoming ? Icons.call_received : Icons.call_made,
                      size: 4.w,
                      color: isIncoming 
                          ? AppTheme.successColor(true)
                          : AppTheme.lightTheme.primaryColor,
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        otherUserName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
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
                      '${fromLanguage.toUpperCase()} → ${toLanguage.toUpperCase()}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      ' • ${_formatDuration(duration)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                
                SizedBox(height: 0.5.h),
                
                Row(
                  children: [
                    if (rating != null) ...[
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < rating ? Icons.star : Icons.star_outline,
                            size: 3.w,
                            color: index < rating 
                                ? AppTheme.warningColor(true)
                                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          );
                        }),
                      ),
                      SizedBox(width: 2.w),
                    ],
                    Text(
                      _formatTimestamp(call['created_at']),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Call Action Button
          IconButton(
            onPressed: () {
              // Navigate to call the same user or start a new call
            },
            icon: Icon(
              Icons.call,
              color: AppTheme.lightTheme.primaryColor,
              size: 5.w,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int minutes) {
    if (minutes < 1) {
      return '<1m';
    } else if (minutes < 60) {
      return '${minutes}m';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return '${hours}h ${remainingMinutes}m';
    }
  }

  String _formatTimestamp(String? timestampStr) {
    if (timestampStr == null) return '';
    
    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      final difference = now.difference(timestamp);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
      }
    } catch (e) {
      return '';
    }
  }
}