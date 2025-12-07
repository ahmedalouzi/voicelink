import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/language_preferences_service.dart';
import './widgets/language_picker_widget.dart';
import './widgets/language_selection_widget.dart';
import './widgets/test_translation_widget.dart';
import './widgets/toggle_setting_widget.dart';
import './widgets/translation_engine_widget.dart';
import './widgets/voice_settings_widget.dart';

class LanguageSettings extends StatefulWidget {
  const LanguageSettings({Key? key}) : super(key: key);

  @override
  State<LanguageSettings> createState() => _LanguageSettingsState();
}

class _LanguageSettingsState extends State<LanguageSettings> {
  final LanguagePreferencesService _prefs = LanguagePreferencesService();
  
  // Language Settings
  String _speakLanguage = 'en';
  String _translateToLanguage = 'es';

  // Language mappings
  final Map<String, Map<String, String>> _languageData = {
    'en': {'name': 'English', 'countryCode': 'US'},
    'es': {'name': 'Spanish', 'countryCode': 'ES'},
    'fr': {'name': 'French', 'countryCode': 'FR'},
    'de': {'name': 'German', 'countryCode': 'DE'},
    'it': {'name': 'Italian', 'countryCode': 'IT'},
    'pt': {'name': 'Portuguese', 'countryCode': 'PT'},
    'ru': {'name': 'Russian', 'countryCode': 'RU'},
    'zh': {'name': 'Chinese', 'countryCode': 'CN'},
    'ja': {'name': 'Japanese', 'countryCode': 'JP'},
    'ko': {'name': 'Korean', 'countryCode': 'KR'},
    'ar': {'name': 'Arabic', 'countryCode': 'SA'},
    'hi': {'name': 'Hindi', 'countryCode': 'IN'},
  };

  // Toggle Settings
  bool _autoLanguageDetection = true;
  bool _offlineTranslation = false;
  bool _highSensitivity = true;
  bool _profanityFilter = true;
  bool _technicalTerminology = false;

  // Voice Settings
  double _speechRate = 1.0;
  String _selectedVoice = 'female';
  String _audioQuality = 'high';

  // Translation Engine
  String _selectedEngine = 'google';

  // UI State
  bool _showLanguagePicker = false;
  String _languagePickerType = '';
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final languages = await _prefs.getLanguages();
      final autoDetect = await _prefs.isAutoDetectEnabled();
      
      setState(() {
        _speakLanguage = languages['source'] ?? 'en';
        _translateToLanguage = languages['target'] ?? 'es';
        _autoLanguageDetection = autoDetect;
      });
    } catch (e) {
      debugPrint('Error loading preferences: $e');
    }
  }

  void _showSpeakLanguagePicker() {
    setState(() {
      _showLanguagePicker = true;
      _languagePickerType = 'speak';
    });
  }

  void _showTranslateLanguagePicker() {
    setState(() {
      _showLanguagePicker = true;
      _languagePickerType = 'translate';
    });
  }

  void _onLanguageSelected(String languageCode) {
    setState(() {
      if (_languagePickerType == 'speak') {
        _speakLanguage = languageCode;
      } else {
        _translateToLanguage = languageCode;
      }
      _hasUnsavedChanges = true;
    });
  }

  void _closLanguagePicker() {
    setState(() {
      _showLanguagePicker = false;
      _languagePickerType = '';
    });
  }

  Future<void> _saveSettings() async {
    // Save to preferences
    final prefs = LanguagePreferencesService();
    await prefs.setLanguages(
      source: _speakLanguage,
      target: _translateToLanguage,
    );
    await prefs.setAutoDetect(_autoLanguageDetection);
    
    setState(() {
      _hasUnsavedChanges = false;
    });

    Fluttertoast.showToast(
      msg: "Language settings saved successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.successColor(true),
      textColor: Colors.white,
    );
    
    // Return true to indicate settings were changed
    Navigator.of(context).pop(true);
  }

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Reset to Defaults',
            style: AppTheme.lightTheme.textTheme.titleLarge,
          ),
          content: Text(
            'Are you sure you want to reset all language settings to their default values? This action cannot be undone.',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _speakLanguage = 'en';
                  _translateToLanguage = 'es';
                  _autoLanguageDetection = true;
                  _offlineTranslation = false;
                  _highSensitivity = true;
                  _profanityFilter = true;
                  _technicalTerminology = false;
                  _speechRate = 1.0;
                  _selectedVoice = 'female';
                  _audioQuality = 'high';
                  _selectedEngine = 'google';
                  _hasUnsavedChanges = true;
                });
                Navigator.of(context).pop();
                Fluttertoast.showToast(
                  msg: "Settings reset to defaults",
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                );
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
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
                        onTap: () => Navigator.of(context).pop(),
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
                      Expanded(
                        child: Text(
                          'Language Settings',
                          style: AppTheme.lightTheme.textTheme.titleLarge,
                        ),
                      ),
                      if (_hasUnsavedChanges)
                        ElevatedButton(
                          onPressed: _saveSettings,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                          ),
                          child: const Text('Save'),
                        ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: 2.h),

                        // Primary Language Selection
                        LanguageSelectionWidget(
                          title: 'Speak',
                          selectedLanguage: _speakLanguage,
                          selectedLanguageName: _languageData[_speakLanguage]
                                  ?['name'] ??
                              'English',
                          selectedCountryCode: _languageData[_speakLanguage]
                                  ?['countryCode'] ??
                              'US',
                          onTap: _showSpeakLanguagePicker,
                        ),

                        // Secondary Language Selection
                        LanguageSelectionWidget(
                          title: 'Translate to',
                          selectedLanguage: _translateToLanguage,
                          selectedLanguageName:
                              _languageData[_translateToLanguage]?['name'] ??
                                  'Spanish',
                          selectedCountryCode:
                              _languageData[_translateToLanguage]
                                      ?['countryCode'] ??
                                  'ES',
                          onTap: _showTranslateLanguagePicker,
                          showMultipleIndicator: true,
                        ),

                        SizedBox(height: 2.h),

                        // Toggle Settings
                        ToggleSettingWidget(
                          title: 'Auto Language Detection',
                          subtitle: 'Automatically detect the spoken language',
                          value: _autoLanguageDetection,
                          onChanged: (value) {
                            setState(() {
                              _autoLanguageDetection = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          iconName: 'auto_awesome',
                        ),

                        ToggleSettingWidget(
                          title: 'Offline Translation',
                          subtitle:
                              'Enable translation without internet connection',
                          value: _offlineTranslation,
                          onChanged: (value) {
                            setState(() {
                              _offlineTranslation = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          iconName: 'cloud_off',
                        ),

                        ToggleSettingWidget(
                          title: 'High Sensitivity',
                          subtitle: 'Improved speech recognition accuracy',
                          value: _highSensitivity,
                          onChanged: (value) {
                            setState(() {
                              _highSensitivity = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          iconName: 'hearing',
                        ),

                        ToggleSettingWidget(
                          title: 'Profanity Filter',
                          subtitle:
                              'Filter inappropriate content in translations',
                          value: _profanityFilter,
                          onChanged: (value) {
                            setState(() {
                              _profanityFilter = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          iconName: 'shield',
                        ),

                        ToggleSettingWidget(
                          title: 'Technical Terminology',
                          subtitle:
                              'Enhanced support for technical and business terms',
                          value: _technicalTerminology,
                          onChanged: (value) {
                            setState(() {
                              _technicalTerminology = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          iconName: 'engineering',
                        ),

                        SizedBox(height: 2.h),

                        // Voice Settings
                        VoiceSettingsWidget(
                          speechRate: _speechRate,
                          onSpeechRateChanged: (value) {
                            setState(() {
                              _speechRate = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          selectedVoice: _selectedVoice,
                          onVoiceChanged: (value) {
                            setState(() {
                              _selectedVoice = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                          selectedQuality: _audioQuality,
                          onQualityChanged: (value) {
                            setState(() {
                              _audioQuality = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                        ),

                        SizedBox(height: 2.h),

                        // Translation Engine
                        TranslationEngineWidget(
                          selectedEngine: _selectedEngine,
                          onEngineChanged: (value) {
                            setState(() {
                              _selectedEngine = value;
                              _hasUnsavedChanges = true;
                            });
                          },
                        ),

                        SizedBox(height: 2.h),

                        // Test Translation
                        const TestTranslationWidget(),

                        SizedBox(height: 2.h),

                        // Reset Button
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _resetToDefaults,
                            icon: CustomIconWidget(
                              iconName: 'refresh',
                              color: AppTheme.lightTheme.colorScheme.error,
                              size: 5.w,
                            ),
                            label: const Text('Reset to Defaults'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  AppTheme.lightTheme.colorScheme.error,
                              side: BorderSide(
                                color: AppTheme.lightTheme.colorScheme.error,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                            ),
                          ),
                        ),

                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Language Picker Overlay
          LanguagePickerWidget(
            selectedLanguage: _languagePickerType == 'speak'
                ? _speakLanguage
                : _translateToLanguage,
            onLanguageSelected: _onLanguageSelected,
            isVisible: _showLanguagePicker,
            onClose: _closLanguagePicker,
          ),
        ],
      ),
    );
  }
}
