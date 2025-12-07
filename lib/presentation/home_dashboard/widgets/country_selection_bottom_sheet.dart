import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CountrySelectionBottomSheet extends StatefulWidget {
  final String currentCountry;
  final Function(String country, String flag) onCountrySelected;

  const CountrySelectionBottomSheet({
    Key? key,
    required this.currentCountry,
    required this.onCountrySelected,
  }) : super(key: key);

  @override
  State<CountrySelectionBottomSheet> createState() =>
      _CountrySelectionBottomSheetState();
}

class _CountrySelectionBottomSheetState
    extends State<CountrySelectionBottomSheet> {
  late List<Map<String, String>> _filteredCountries;

  final List<Map<String, String>> _countries = [
    {'name': 'United States', 'flag': '🇺🇸', 'code': 'US'},
    {'name': 'United Kingdom', 'flag': '🇬🇧', 'code': 'GB'},
    {'name': 'Spain', 'flag': '🇪🇸', 'code': 'ES'},
    {'name': 'France', 'flag': '🇫🇷', 'code': 'FR'},
    {'name': 'Germany', 'flag': '🇩🇪', 'code': 'DE'},
    {'name': 'Italy', 'flag': '🇮🇹', 'code': 'IT'},
    {'name': 'China', 'flag': '🇨🇳', 'code': 'CN'},
    {'name': 'Japan', 'flag': '🇯🇵', 'code': 'JP'},
    {'name': 'South Korea', 'flag': '🇰🇷', 'code': 'KR'},
    {'name': 'India', 'flag': '🇮🇳', 'code': 'IN'},
    {'name': 'Brazil', 'flag': '🇧🇷', 'code': 'BR'},
    {'name': 'Mexico', 'flag': '🇲🇽', 'code': 'MX'},
    {'name': 'Canada', 'flag': '🇨🇦', 'code': 'CA'},
    {'name': 'Australia', 'flag': '🇦🇺', 'code': 'AU'},
    {'name': 'Russia', 'flag': '🇷🇺', 'code': 'RU'},
    {'name': 'Turkey', 'flag': '🇹🇷', 'code': 'TR'},
    {'name': 'Saudi Arabia', 'flag': '🇸🇦', 'code': 'SA'},
    {'name': 'Egypt', 'flag': '🇪🇬', 'code': 'EG'},
    {'name': 'Nigeria', 'flag': '🇳🇬', 'code': 'NG'},
    {'name': 'South Africa', 'flag': '🇿🇦', 'code': 'ZA'},
    {'name': 'Argentina', 'flag': '🇦🇷', 'code': 'AR'},
    {'name': 'Colombia', 'flag': '🇨🇴', 'code': 'CO'},
    {'name': 'Poland', 'flag': '🇵🇱', 'code': 'PL'},
    {'name': 'Netherlands', 'flag': '🇳🇱', 'code': 'NL'},
    {'name': 'Sweden', 'flag': '🇸🇪', 'code': 'SE'},
    {'name': 'Norway', 'flag': '🇳🇴', 'code': 'NO'},
    {'name': 'Denmark', 'flag': '🇩🇰', 'code': 'DK'},
    {'name': 'Finland', 'flag': '🇫🇮', 'code': 'FI'},
    {'name': 'Portugal', 'flag': '🇵🇹', 'code': 'PT'},
    {'name': 'Greece', 'flag': '🇬🇷', 'code': 'GR'},
    {'name': 'Thailand', 'flag': '🇹🇭', 'code': 'TH'},
    {'name': 'Vietnam', 'flag': '🇻🇳', 'code': 'VN'},
    {'name': 'Philippines', 'flag': '🇵🇭', 'code': 'PH'},
    {'name': 'Indonesia', 'flag': '🇮🇩', 'code': 'ID'},
    {'name': 'Malaysia', 'flag': '🇲🇾', 'code': 'MY'},
    {'name': 'Singapore', 'flag': '🇸🇬', 'code': 'SG'},
    {'name': 'Pakistan', 'flag': '🇵🇰', 'code': 'PK'},
    {'name': 'Bangladesh', 'flag': '🇧🇩', 'code': 'BD'},
    {'name': 'Israel', 'flag': '🇮🇱', 'code': 'IL'},
    {'name': 'UAE', 'flag': '🇦🇪', 'code': 'AE'},
  ];

  @override
  void initState() {
    super.initState();
    _filteredCountries = List.from(_countries);
  }

  void _filterCountries(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCountries = List.from(_countries);
      } else {
        _filteredCountries = _countries
            .where((country) =>
                country['name']!.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          SizedBox(height: 2.h),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Country',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: TextField(
              onChanged: _filterCountries,
              decoration: InputDecoration(
                hintText: 'Search countries...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                filled: true,
                fillColor: AppTheme.lightTheme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 4.w,
                  vertical: 1.5.h,
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Countries list
          Expanded(
            child: _filteredCountries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'search_off',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 48,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'No countries found',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    itemCount: _filteredCountries.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: AppTheme.lightTheme.colorScheme.outline,
                    ),
                    itemBuilder: (context, index) {
                      final country = _filteredCountries[index];
                      final isSelected =
                          country['name'] == widget.currentCountry;

                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 1.h,
                        ),
                        leading: Container(
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.lightTheme.primaryColor.withAlpha(26)
                                : AppTheme.lightTheme.colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              country['flag']!,
                              style: TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                        title: Text(
                          country['name']!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? AppTheme.lightTheme.primaryColor
                                    : AppTheme.lightTheme.colorScheme.onSurface,
                              ),
                        ),
                        trailing: isSelected
                            ? CustomIconWidget(
                                iconName: 'check_circle',
                                color: AppTheme.lightTheme.primaryColor,
                                size: 24,
                              )
                            : null,
                        onTap: () {
                          widget.onCountrySelected(
                            country['name']!,
                            country['flag']!,
                          );
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
