import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class LanguageExpertiseWidget extends StatelessWidget {
  final List<Map<String, dynamic>> languages;
  final VoidCallback onAdd;
  final Function(String) onRemove;

  const LanguageExpertiseWidget({
    Key? key,
    required this.languages,
    required this.onAdd,
    required this.onRemove,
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
                    Icons.translate,
                    color: AppTheme.lightTheme.primaryColor,
                    size: 6.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Language Expertise',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: onAdd,
                icon: Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.lightTheme.primaryColor,
                  size: 6.w,
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          if (languages.isEmpty)
            _buildEmptyState(context)
          else
            Column(
              children:
                  languages
                      .map(
                        (language) => _buildLanguageItem(
                          context: context,
                          language: language,
                        ),
                      )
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
            Icons.language_outlined,
            size: 15.w,
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: 2.h),
          Text(
            'No languages added yet',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Add your language skills to help others find you for conversations',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageItem({
    required BuildContext context,
    required Map<String, dynamic> language,
  }) {
    final proficiency = language['proficiency'] ?? 'beginner';
    final isPrimary = language['is_primary'] ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color:
            isPrimary
                ? AppTheme.lightTheme.primaryColor.withAlpha(26)
                : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isPrimary
                  ? AppTheme.lightTheme.primaryColor.withAlpha(77)
                  : AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Language Flag Placeholder
          Container(
            width: 12.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(51),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                _getLanguageFlag(language['language_code'] ?? 'en'),
                style: TextStyle(fontSize: 5.w),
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
                    Text(
                      language['language_name'] ?? 'Unknown',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isPrimary) ...[
                      SizedBox(width: 2.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 0.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'PRIMARY',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    _buildProficiencyIndicator(proficiency),
                    SizedBox(width: 2.w),
                    Text(
                      proficiency.toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getProficiencyColor(proficiency),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'remove') {
                _showRemoveConfirmation(context, language);
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: AppTheme.lightTheme.colorScheme.error,
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Remove',
                          style: TextStyle(
                            color: AppTheme.lightTheme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
            child: Icon(
              Icons.more_vert,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 5.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProficiencyIndicator(String proficiency) {
    final levels = ['beginner', 'intermediate', 'fluent', 'native'];
    final currentLevel = levels.indexOf(proficiency.toLowerCase()) + 1;

    return Row(
      children: List.generate(4, (index) {
        return Container(
          margin: EdgeInsets.only(right: 0.5.w),
          width: 1.5.w,
          height: 1.5.w,
          decoration: BoxDecoration(
            color:
                index < currentLevel
                    ? _getProficiencyColor(proficiency)
                    : AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Color _getProficiencyColor(String proficiency) {
    switch (proficiency.toLowerCase()) {
      case 'beginner':
        return AppTheme.lightTheme.colorScheme.error;
      case 'intermediate':
        return AppTheme.warningColor(true);
      case 'fluent':
        return AppTheme.lightTheme.primaryColor;
      case 'native':
        return AppTheme.successColor(true);
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  String _getLanguageFlag(String languageCode) {
    final flags = {
      'en': '🇺🇸',
      'es': '🇪🇸',
      'fr': '🇫🇷',
      'de': '🇩🇪',
      'it': '🇮🇹',
      'pt': '🇵🇹',
      'ru': '🇷🇺',
      'zh': '🇨🇳',
      'ja': '🇯🇵',
      'ko': '🇰🇷',
      'ar': '🇸🇦',
      'hi': '🇮🇳',
      'th': '🇹🇭',
      'vi': '🇻🇳',
      'tr': '🇹🇷',
      'pl': '🇵🇱',
      'nl': '🇳🇱',
      'sv': '🇸🇪',
      'da': '🇩🇰',
      'no': '🇳🇴',
      'fi': '🇫🇮',
    };
    return flags[languageCode.toLowerCase()] ?? '🌐';
  }

  void _showRemoveConfirmation(
    BuildContext context,
    Map<String, dynamic> language,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Remove Language'),
            content: Text(
              'Are you sure you want to remove ${language['language_name']} from your profile?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onRemove(language['id']);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.error,
                  foregroundColor: AppTheme.lightTheme.colorScheme.onError,
                ),
                child: Text('Remove'),
              ),
            ],
          ),
    );
  }
}
