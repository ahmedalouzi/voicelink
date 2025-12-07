import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LanguagePreferencesWidget extends StatelessWidget {
  final List<Map<String, dynamic>> languages;
  final Function(List<Map<String, dynamic>>) onLanguagesChanged;

  const LanguagePreferencesWidget({
    Key? key,
    required this.languages,
    required this.onLanguagesChanged,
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Language Preferences',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _addLanguage(context),
                icon: CustomIconWidget(
                  iconName: 'add',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 16,
                ),
                label: Text(
                  'Add',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          if (languages.isEmpty)
            Center(
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'translate',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 32,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'No languages added yet',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            )
          else
            ...languages.asMap().entries.map((entry) {
              final index = entry.key;
              final language = entry.value;
              return _buildLanguageItem(context, language, index);
            }).toList(),

          SizedBox(height: 3.h),

          // Translation Pairs Section
          Text(
            'Preferred Translation Pairs',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 1.h),

          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withAlpha(77),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'swap_horiz',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Languages marked for translation will be automatically paired for calls.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.primaryColor,
                          height: 1.3,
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

  Widget _buildLanguageItem(
    BuildContext context,
    Map<String, dynamic> language,
    int index,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.primaryColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  language['name'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              SizedBox(width: 2.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline.withAlpha(
                      77,
                    ),
                  ),
                ),
                child: Text(
                  language['proficiency'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              Spacer(),
              PopupMenuButton<String>(
                icon: CustomIconWidget(
                  iconName: 'more_vert',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 16,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _editLanguage(context, language, index);
                  } else if (value == 'delete') {
                    _deleteLanguage(index);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'edit',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'delete',
                          color: Colors.red,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text('Remove', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Checkbox(
                      value: language['isTranslation'] as bool? ?? false,
                      onChanged: (value) {
                        _toggleTranslation(index, value ?? false);
                      },
                      activeColor: AppTheme.lightTheme.primaryColor,
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        'Use for translation matching',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addLanguage(BuildContext context) {
    final availableLanguages = [
      'English',
      'Spanish',
      'French',
      'German',
      'Italian',
      'Portuguese',
      'Russian',
      'Mandarin',
      'Japanese',
      'Korean',
      'Arabic',
      'Hindi',
      'Dutch',
      'Swedish',
      'Norwegian',
      'Danish',
      'Finnish',
    ];

    final proficiencyLevels = ['Native', 'Fluent', 'Intermediate', 'Beginner'];

    String? selectedLanguage;
    String selectedProficiency = 'Intermediate';
    bool isForTranslation = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Language',
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedLanguage,
                items: availableLanguages
                    .where(
                      (lang) => !languages.any(
                        (existing) => existing['name'] == lang,
                      ),
                    )
                    .map(
                      (lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(lang),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLanguage = value;
                  });
                },
              ),
              SizedBox(height: 2.h),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Proficiency Level',
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedProficiency,
                items: proficiencyLevels
                    .map(
                      (level) => DropdownMenuItem(
                        value: level,
                        child: Text(level),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedProficiency = value ?? 'Intermediate';
                  });
                },
              ),
              SizedBox(height: 1.h),
              CheckboxListTile(
                title: Text(
                  'Use for translation matching',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: isForTranslation,
                onChanged: (value) {
                  setState(() {
                    isForTranslation = value ?? false;
                  });
                },
                activeColor: AppTheme.lightTheme.primaryColor,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: selectedLanguage != null
                  ? () {
                      final newLanguage = {
                        'name': selectedLanguage!,
                        'proficiency': selectedProficiency,
                        'isTranslation': isForTranslation,
                      };

                      final updatedLanguages =
                          List<Map<String, dynamic>>.from(languages)
                            ..add(newLanguage);

                      onLanguagesChanged(updatedLanguages);
                      Navigator.pop(context);
                    }
                  : null,
              child: Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _editLanguage(
    BuildContext context,
    Map<String, dynamic> language,
    int index,
  ) {
    final proficiencyLevels = ['Native', 'Fluent', 'Intermediate', 'Beginner'];

    String selectedProficiency = language['proficiency'] as String;
    bool isForTranslation = language['isTranslation'] as bool? ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Edit ${language['name']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Proficiency Level',
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedProficiency,
                items: proficiencyLevels
                    .map(
                      (level) => DropdownMenuItem(
                        value: level,
                        child: Text(level),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedProficiency = value ?? 'Intermediate';
                  });
                },
              ),
              SizedBox(height: 1.h),
              CheckboxListTile(
                title: Text(
                  'Use for translation matching',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: isForTranslation,
                onChanged: (value) {
                  setState(() {
                    isForTranslation = value ?? false;
                  });
                },
                activeColor: AppTheme.lightTheme.primaryColor,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final updatedLanguages =
                    List<Map<String, dynamic>>.from(languages);
                updatedLanguages[index] = {
                  ...language,
                  'proficiency': selectedProficiency,
                  'isTranslation': isForTranslation,
                };

                onLanguagesChanged(updatedLanguages);
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteLanguage(int index) {
    final updatedLanguages = List<Map<String, dynamic>>.from(languages)
      ..removeAt(index);
    onLanguagesChanged(updatedLanguages);
  }

  void _toggleTranslation(int index, bool value) {
    final updatedLanguages = List<Map<String, dynamic>>.from(languages);
    updatedLanguages[index] = {
      ...updatedLanguages[index],
      'isTranslation': value,
    };
    onLanguagesChanged(updatedLanguages);
  }
}
