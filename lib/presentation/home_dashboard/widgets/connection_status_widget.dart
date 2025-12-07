import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ConnectionStatusWidget extends StatelessWidget {
  final bool isConnected;
  final String translationLanguage;

  const ConnectionStatusWidget({
    Key? key,
    required this.isConnected,
    required this.translationLanguage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isConnected
            ? AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1)
            : AppTheme.warningColor(true).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isConnected
                  ? AppTheme.lightTheme.colorScheme.tertiary
                  : AppTheme.warningColor(true),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            isConnected ? 'Connected • $translationLanguage' : 'Offline Mode',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isConnected
                      ? AppTheme.lightTheme.colorScheme.tertiary
                      : AppTheme.warningColor(true),
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
