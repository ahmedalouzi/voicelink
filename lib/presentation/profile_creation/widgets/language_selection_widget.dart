import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class LanguageSelectionWidget extends StatelessWidget {
  final List<Map<String, dynamic>> selectedLanguages;
  final Function(List<Map<String, dynamic>>) onLanguagesChanged;

  const LanguageSelectionWidget({
    Key? key,
    required this.selectedLanguages,
    required this.onLanguagesChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),

          // Selected Languages
          if (selectedLanguages.isNotEmpty) ...[
            Text(
              'Your Languages',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 2.h),
            ...selectedLanguages.map(
              (language) => _buildLanguageCard(
                context: context,
                language: language,
                onRemove: () => _removeLanguage(language),
                onProficiencyChange:
                    (proficiency) => _updateProficiency(language, proficiency),
              ),
            ),
            SizedBox(height: 3.h),
          ],

          // Add Language Button
          OutlinedButton.icon(
            onPressed: () => _showLanguageSelectionDialog(context),
            icon: Icon(Icons.add),
            label: Text('Add Language'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            ),
          ),

          SizedBox(height: 4.h),

          // Popular Languages Section
          _buildPopularLanguagesSection(context),

          SizedBox(height: 4.h),

          // Benefits Card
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
                      Icons.workspace_premium_outlined,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 6.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Why Add Languages?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildBenefit(
                  context: context,
                  icon: Icons.people_alt_outlined,
                  text: 'Find better conversation partners',
                ),
                _buildBenefit(
                  context: context,
                  icon: Icons.search_outlined,
                  text: 'Appear in relevant language searches',
                ),
                _buildBenefit(
                  context: context,
                  icon: Icons.translate_outlined,
                  text: 'Get matched with native speakers',
                ),
                _buildBenefit(
                  context: context,
                  icon: Icons.trending_up_outlined,
                  text: 'Practice and improve your skills',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard({
    required BuildContext context,
    required Map<String, dynamic> language,
    required VoidCallback onRemove,
    required Function(String) onProficiencyChange,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Language Flag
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
                    Text(
                      language['language_name'] ?? 'Unknown',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${language['proficiency']?.toString().toUpperCase() ?? 'BEGINNER'} Level',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getProficiencyColor(language['proficiency']),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: onRemove,
                icon: Icon(
                  Icons.close,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Proficiency Selector
          Row(
            children: [
              Text(
                'Proficiency:',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children:
                      ['beginner', 'intermediate', 'fluent', 'native']
                          .map(
                            (level) => _buildProficiencyButton(
                              context: context,
                              level: level,
                              isSelected: language['proficiency'] == level,
                              onTap: () => onProficiencyChange(level),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProficiencyButton({
    required BuildContext context,
    required String level,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected ? _getProficiencyColor(level) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _getProficiencyColor(level), width: 1.5),
        ),
        child: Text(
          level.substring(0, 1).toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isSelected ? Colors.white : _getProficiencyColor(level),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPopularLanguagesSection(BuildContext context) {
    final popularLanguages = [
      {'code': 'es', 'name': 'Spanish'},
      {'code': 'fr', 'name': 'French'},
      {'code': 'de', 'name': 'German'},
      {'code': 'it', 'name': 'Italian'},
      {'code': 'pt', 'name': 'Portuguese'},
      {'code': 'ru', 'name': 'Russian'},
      {'code': 'zh', 'name': 'Chinese'},
      {'code': 'ja', 'name': 'Japanese'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Languages',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children:
              popularLanguages.map((lang) {
                final isAlreadyAdded = selectedLanguages.any(
                  (selected) => selected['language_code'] == lang['code'],
                );

                return GestureDetector(
                  onTap: isAlreadyAdded ? null : () => _addQuickLanguage(lang),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isAlreadyAdded
                              ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                                  .withAlpha(26)
                              : AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isAlreadyAdded
                                ? AppTheme
                                    .lightTheme
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withAlpha(77)
                                : AppTheme.lightTheme.primaryColor.withAlpha(
                                  128,
                                ),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getLanguageFlag(lang['code']!),
                          style: TextStyle(fontSize: 4.w),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          lang['name']!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                isAlreadyAdded
                                    ? AppTheme
                                        .lightTheme
                                        .colorScheme
                                        .onSurfaceVariant
                                    : AppTheme.lightTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isAlreadyAdded) ...[
                          SizedBox(width: 1.w),
                          Icon(
                            Icons.check,
                            size: 4.w,
                            color:
                                AppTheme
                                    .lightTheme
                                    .colorScheme
                                    .onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildBenefit({
    required BuildContext context,
    required IconData icon,
    required String text,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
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

  void _showLanguageSelectionDialog(BuildContext context) {
    final languageController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Add Language'),
            content: TextField(
              controller: languageController,
              decoration: InputDecoration(
                labelText: 'Language Name',
                hintText: 'e.g., Spanish, French, German',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final languageName = languageController.text.trim();
                  if (languageName.isNotEmpty) {
                    Navigator.pop(context);
                    _addCustomLanguage(languageName);
                  }
                },
                child: Text('Add'),
              ),
            ],
          ),
    );
  }

  void _addQuickLanguage(Map<String, String> language) {
    final newLanguage = {
      'language_code': language['code']!,
      'language_name': language['name']!,
      'proficiency': 'beginner',
      'is_primary': selectedLanguages.isEmpty,
    };

    final updatedLanguages = [...selectedLanguages, newLanguage];
    onLanguagesChanged(updatedLanguages);
  }

  void _addCustomLanguage(String languageName) {
    final languageCode = languageName.toLowerCase().substring(0, 2);
    final newLanguage = {
      'language_code': languageCode,
      'language_name': languageName,
      'proficiency': 'beginner',
      'is_primary': selectedLanguages.isEmpty,
    };

    final updatedLanguages = [...selectedLanguages, newLanguage];
    onLanguagesChanged(updatedLanguages);
  }

  void _removeLanguage(Map<String, dynamic> language) {
    final updatedLanguages =
        selectedLanguages
            .where((lang) => lang['language_code'] != language['language_code'])
            .toList();
    onLanguagesChanged(updatedLanguages);
  }

  void _updateProficiency(Map<String, dynamic> language, String proficiency) {
    final updatedLanguages =
        selectedLanguages.map((lang) {
          if (lang['language_code'] == language['language_code']) {
            return {...lang, 'proficiency': proficiency};
          }
          return lang;
        }).toList();
    onLanguagesChanged(updatedLanguages);
  }

  Color _getProficiencyColor(String? proficiency) {
    switch (proficiency?.toLowerCase()) {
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
    };
    return flags[languageCode.toLowerCase()] ?? '🌐';
  }
}
