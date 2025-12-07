import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterControlsWidget extends StatelessWidget {
  final String selectedGender;
  final String selectedCountry;
  final Function(String) onGenderChange;
  final Function(String) onCountryChange;

  const FilterControlsWidget({
    Key? key,
    required this.selectedGender,
    required this.selectedCountry,
    required this.onGenderChange,
    required this.onCountryChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildFilterButton(
            context: context,
            label: 'Gender',
            value: selectedGender,
            onTap: () => _showGenderPicker(context),
          ),
          SizedBox(width: 4.w),
          _buildFilterButton(
            context: context,
            label: 'Country',
            value: selectedCountry,
            onTap: () => _showCountryPicker(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required BuildContext context,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(230),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            SizedBox(width: 2.w),
            CustomIconWidget(
              iconName: 'keyboard_arrow_up',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showGenderPicker(BuildContext context) {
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
                  'Select Gender',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                _buildPickerItem(context, 'All', () {
                  Navigator.pop(context);
                  onGenderChange('All');
                }),
                _buildPickerItem(context, 'Male', () {
                  Navigator.pop(context);
                  onGenderChange('Male');
                }),
                _buildPickerItem(context, 'Female', () {
                  Navigator.pop(context);
                  onGenderChange('Female');
                }),
                SizedBox(height: 2.h),
              ],
            ),
          ),
    );
  }

  void _showCountryPicker(BuildContext context) {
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
                  'Select Country',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                _buildPickerItem(context, 'All', () {
                  Navigator.pop(context);
                  onCountryChange('All');
                }),
                _buildPickerItem(context, 'USA', () {
                  Navigator.pop(context);
                  onCountryChange('USA');
                }),
                _buildPickerItem(context, 'UK', () {
                  Navigator.pop(context);
                  onCountryChange('UK');
                }),
                _buildPickerItem(context, 'Japan', () {
                  Navigator.pop(context);
                  onCountryChange('Japan');
                }),
                _buildPickerItem(context, 'Spain', () {
                  Navigator.pop(context);
                  onCountryChange('Spain');
                }),
                SizedBox(height: 2.h),
              ],
            ),
          ),
    );
  }

  Widget _buildPickerItem(
    BuildContext context,
    String value,
    VoidCallback onTap,
  ) {
    return ListTile(
      title: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onTap,
    );
  }
}
