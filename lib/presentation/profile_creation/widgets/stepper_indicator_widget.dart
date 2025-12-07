import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class StepperIndicatorWidget extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const StepperIndicatorWidget({
    Key? key,
    required this.currentStep,
    required this.totalSteps,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: List.generate(totalSteps, (index) {
          return Expanded(
            child: Row(
              children: [
                Expanded(child: _buildStepIndicator(context, index)),
                if (index < totalSteps - 1)
                  Container(
                    width: 4.w,
                    height: 2,
                    margin: EdgeInsets.symmetric(horizontal: 1.w),
                    decoration: BoxDecoration(
                      color:
                          index < currentStep
                              ? AppTheme.lightTheme.primaryColor
                              : AppTheme.lightTheme.colorScheme.outline
                                  .withAlpha(77),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepIndicator(BuildContext context, int stepIndex) {
    final bool isCompleted = stepIndex < currentStep;
    final bool isCurrent = stepIndex == currentStep;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Column(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color:
                  isCompleted
                      ? AppTheme.lightTheme.primaryColor
                      : isCurrent
                      ? AppTheme.lightTheme.primaryColor
                      : AppTheme.lightTheme.colorScheme.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color:
                    isCompleted || isCurrent
                        ? AppTheme.lightTheme.primaryColor
                        : AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
                width: isCompleted || isCurrent ? 2 : 1,
              ),
              boxShadow:
                  isCompleted || isCurrent
                      ? [
                        BoxShadow(
                          color: AppTheme.lightTheme.primaryColor.withAlpha(77),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ]
                      : null,
            ),
            child: Center(
              child:
                  isCompleted
                      ? Icon(
                        Icons.check,
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                        size: 5.w,
                      )
                      : isCurrent
                      ? Container(
                        width: 4.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          shape: BoxShape.circle,
                        ),
                      )
                      : Text(
                        '${stepIndex + 1}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
            ),
          ),

          SizedBox(height: 1.h),

          Text(
            _getStepLabel(stepIndex),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color:
                  isCompleted || isCurrent
                      ? AppTheme.lightTheme.primaryColor
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight:
                  isCompleted || isCurrent ? FontWeight.w600 : FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getStepLabel(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return 'Photo';
      case 1:
        return 'Info';
      case 2:
        return 'Languages';
      case 3:
        return 'Privacy';
      default:
        return 'Step ${stepIndex + 1}';
    }
  }
}
