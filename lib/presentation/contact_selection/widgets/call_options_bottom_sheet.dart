import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CallOptionsBottomSheet extends StatefulWidget {
  final Map<String, dynamic> contact;
  final Function(String callType, String language) onCallInitiated;

  const CallOptionsBottomSheet({
    Key? key,
    required this.contact,
    required this.onCallInitiated,
  }) : super(key: key);

  @override
  State<CallOptionsBottomSheet> createState() => _CallOptionsBottomSheetState();
}

class _CallOptionsBottomSheetState extends State<CallOptionsBottomSheet> {
  String _selectedLanguage = 'EN';

  final List<Map<String, dynamic>> _languages = [
    {'code': 'EN', 'name': 'English', 'flag': '🇬🇧'},
    {'code': 'ES', 'name': 'Spanish', 'flag': '🇪🇸'},
    {'code': 'FR', 'name': 'French', 'flag': '🇫🇷'},
    {'code': 'DE', 'name': 'German', 'flag': '🇩🇪'},
    {'code': 'IT', 'name': 'Italian', 'flag': '🇮🇹'},
    {'code': 'PT', 'name': 'Portuguese', 'flag': '🇵🇹'},
    {'code': 'RU', 'name': 'Russian', 'flag': '🇷🇺'},
    {'code': 'ZH', 'name': 'Chinese', 'flag': '🇨🇳'},
    {'code': 'JA', 'name': 'Japanese', 'flag': '🇯🇵'},
    {'code': 'KO', 'name': 'Korean', 'flag': '🇰🇷'},
    {'code': 'AR', 'name': 'Arabic', 'flag': '🇸🇦'},
    {'code': 'HI', 'name': 'Hindi', 'flag': '🇮🇳'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.contact['preferredLanguage'] ?? 'EN';
  }

  void _handleVideoCall() {
    Navigator.pop(context);
    widget.onCallInitiated('video', _selectedLanguage);
  }

  void _handleVoiceCall() {
    Navigator.pop(context);
    widget.onCallInitiated('voice', _selectedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 10.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Call ${widget.contact['name']}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: 1.h),
                Text(
                  widget.contact['phoneNumber'] ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Language Selection
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Translation Language',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: 2.h),
                Container(
                  height: 15.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _languages.length,
                    itemBuilder: (context, index) {
                      final language = _languages[index];
                      final isSelected = _selectedLanguage == language['code'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedLanguage = language['code'];
                          });
                        },
                        child: Container(
                          width: 20.w,
                          margin: EdgeInsets.only(
                            right: 3.w,
                          ),
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.lightTheme.primaryColor.withAlpha(26)
                                : AppTheme
                                    .lightTheme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.lightTheme.primaryColor
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                language['flag'],
                                style: TextStyle(fontSize: 32),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                language['name'],
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? AppTheme.lightTheme.primaryColor
                                          : AppTheme.lightTheme.colorScheme
                                              .onSurfaceVariant,
                                    ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Call Options
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                // Video Call Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _handleVideoCall,
                    icon: CustomIconWidget(
                      iconName: 'videocam',
                      color: Colors.white,
                      size: 24,
                    ),
                    label: Text(
                      'Video Call',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.lightTheme.primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 1.8.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 3.w),

                // Voice Call Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _handleVoiceCall,
                    icon: CustomIconWidget(
                      iconName: 'call',
                      color: AppTheme.lightTheme.primaryColor,
                      size: 24,
                    ),
                    label: Text(
                      'Voice Call',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.primaryColor,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.8.h),
                      side: BorderSide(
                        color: AppTheme.lightTheme.primaryColor,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),
        ],
      ),
    );
  }
}
