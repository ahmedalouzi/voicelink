import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class FastScrollIndicator extends StatelessWidget {
  final List<String> letters;
  final Function(String) onLetterTap;
  final String? activeLetter;

  const FastScrollIndicator({
    Key? key,
    required this.letters,
    required this.onLetterTap,
    this.activeLetter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 1.w,
      top: 0,
      bottom: 0,
      child: Container(
        width: 8.w,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: letters.map((letter) {
            final bool isActive = letter == activeLetter;
            return GestureDetector(
              onTap: () => onLetterTap(letter),
              child: Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.symmetric(vertical: 0.2.h),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.lightTheme.colorScheme.primary
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isActive
                              ? AppTheme.lightTheme.colorScheme.onPrimary
                              : AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 10.sp,
                        ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
