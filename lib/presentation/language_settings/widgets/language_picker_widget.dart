import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LanguagePickerWidget extends StatefulWidget {
  final String selectedLanguage;
  final Function(String) onLanguageSelected;
  final bool isVisible;
  final VoidCallback onClose;

  const LanguagePickerWidget({
    Key? key,
    required this.selectedLanguage,
    required this.onLanguageSelected,
    required this.isVisible,
    required this.onClose,
  }) : super(key: key);

  @override
  State<LanguagePickerWidget> createState() => _LanguagePickerWidgetState();
}

class _LanguagePickerWidgetState extends State<LanguagePickerWidget> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredLanguages = [];

  final List<Map<String, dynamic>> _languages = [
    {
      'code': 'en',
      'name': 'English',
      'nativeName': 'English',
      'countryCode': 'US',
    },
    {
      'code': 'es',
      'name': 'Spanish',
      'nativeName': 'Español',
      'countryCode': 'ES',
    },
    {
      'code': 'fr',
      'name': 'French',
      'nativeName': 'Français',
      'countryCode': 'FR',
    },
    {
      'code': 'de',
      'name': 'German',
      'nativeName': 'Deutsch',
      'countryCode': 'DE',
    },
    {
      'code': 'it',
      'name': 'Italian',
      'nativeName': 'Italiano',
      'countryCode': 'IT',
    },
    {
      'code': 'pt',
      'name': 'Portuguese',
      'nativeName': 'Português',
      'countryCode': 'PT',
    },
    {
      'code': 'ru',
      'name': 'Russian',
      'nativeName': 'Русский',
      'countryCode': 'RU',
    },
    {
      'code': 'zh',
      'name': 'Chinese',
      'nativeName': '中文',
      'countryCode': 'CN',
    },
    {
      'code': 'ja',
      'name': 'Japanese',
      'nativeName': '日本語',
      'countryCode': 'JP',
    },
    {
      'code': 'ko',
      'name': 'Korean',
      'nativeName': '한국어',
      'countryCode': 'KR',
    },
    {
      'code': 'ar',
      'name': 'Arabic',
      'nativeName': 'العربية',
      'countryCode': 'SA',
    },
    {
      'code': 'hi',
      'name': 'Hindi',
      'nativeName': 'हिन्दी',
      'countryCode': 'IN',
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredLanguages = List.from(_languages);
    _filteredLanguages
        .sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
  }

  void _filterLanguages(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredLanguages = List.from(_languages);
      } else {
        _filteredLanguages = _languages.where((language) {
          final name = (language['name'] as String).toLowerCase();
          final nativeName = (language['nativeName'] as String).toLowerCase();
          final searchQuery = query.toLowerCase();
          return name.contains(searchQuery) || nativeName.contains(searchQuery);
        }).toList();
      }
      _filteredLanguages
          .sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onClose,
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      child: CustomIconWidget(
                        iconName: 'arrow_back',
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                        size: 6.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Select Language',
                    style: AppTheme.lightTheme.textTheme.titleLarge,
                  ),
                ],
              ),
            ),

            // Search Bar
            Container(
              padding: EdgeInsets.all(4.w),
              child: TextField(
                controller: _searchController,
                onChanged: _filterLanguages,
                decoration: InputDecoration(
                  hintText: 'Search languages...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'search',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 5.w,
                    ),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _filterLanguages('');
                          },
                          child: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'clear',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 5.w,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),

            // Language List
            Expanded(
              child: ListView.builder(
                itemCount: _filteredLanguages.length,
                itemBuilder: (context, index) {
                  final language = _filteredLanguages[index];
                  final isSelected =
                      language['code'] == widget.selectedLanguage;

                  return Container(
                    margin:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.1)
                          : AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(
                              color: AppTheme.lightTheme.colorScheme.primary,
                              width: 2,
                            )
                          : null,
                    ),
                    child: ListTile(
                      onTap: () {
                        widget.onLanguageSelected(language['code'] as String);
                        widget.onClose();
                      },
                      leading: Container(
                        width: 10.w,
                        height: 6.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline,
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: CountryFlag.fromCountryCode(
                            language['countryCode'] as String,
                            theme: ImageTheme(
                              width: 10.w,
                              height: 6.h,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        language['name'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.primary
                              : AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        language['nativeName'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: isSelected
                          ? CustomIconWidget(
                              iconName: 'check_circle',
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 6.w,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}