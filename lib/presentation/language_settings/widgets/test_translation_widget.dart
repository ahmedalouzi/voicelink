import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TestTranslationWidget extends StatefulWidget {
  const TestTranslationWidget({Key? key}) : super(key: key);

  @override
  State<TestTranslationWidget> createState() => _TestTranslationWidgetState();
}

class _TestTranslationWidgetState extends State<TestTranslationWidget> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isPlaying = false;
  String _testText = '';
  String _translatedText = '';
  final TextEditingController _textController = TextEditingController();

  final List<Map<String, String>> _samplePhrases = [
    {
      'original': 'Hello, how are you today?',
      'translated': 'Hola, ¿cómo estás hoy?',
    },
    {
      'original': 'Thank you for your help.',
      'translated': 'Gracias por tu ayuda.',
    },
    {
      'original': 'Where is the nearest restaurant?',
      'translated': '¿Dónde está el restaurante más cercano?',
    },
    {
      'original': 'I would like to make a reservation.',
      'translated': 'Me gustaría hacer una reserva.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {
        _testText = _textController.text;
      });
    });
  }

  Future<bool> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _startRecording() async {
    if (await _requestMicrophonePermission()) {
      try {
        await _audioRecorder.start(const RecordConfig(), path: 'temp_recording.m4a');
        setState(() {
          _isRecording = true;
        });
      } catch (e) {
        // Handle error silently
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        if (path != null) {
          _testText = 'Voice recording processed successfully';
          _translatedText = 'Grabación de voz procesada exitosamente';
        }
      });
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _simulateTranslation() {
    if (_testText.isNotEmpty) {
      // Simulate translation with a sample phrase
      final sample = _samplePhrases.firstWhere(
        (phrase) =>
            phrase['original']!.toLowerCase().contains(_testText.toLowerCase()),
        orElse: () => _samplePhrases[0],
      );

      setState(() {
        _translatedText = sample['translated']!;
      });
    }
  }

  void _playTranslation() {
    setState(() {
      _isPlaying = true;
    });

    // Simulate audio playback
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  void _useSamplePhrase(String phrase, String translation) {
    _textController.text = phrase;
    setState(() {
      _testText = phrase;
      _translatedText = translation;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'play_circle',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  'Test Translation',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Sample Phrases
            Text(
              'Try Sample Phrases',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            SizedBox(
              height: 5.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _samplePhrases.length,
                separatorBuilder: (context, index) => SizedBox(width: 2.w),
                itemBuilder: (context, index) {
                  final phrase = _samplePhrases[index];
                  return GestureDetector(
                    onTap: () => _useSamplePhrase(
                      phrase['original']!,
                      phrase['translated']!,
                    ),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        phrase['original']!.split(' ').take(3).join(' ') +
                            '...',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 3.h),

            // Text Input
            TextField(
              controller: _textController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Type a phrase to translate or use voice recording...',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 2.h),

            // Recording and Translation Controls
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRecording ? _stopRecording : _startRecording,
                    icon: CustomIconWidget(
                      iconName: _isRecording ? 'stop' : 'mic',
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                      size: 5.w,
                    ),
                    label: Text(
                        _isRecording ? 'Stop Recording' : 'Start Recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording
                          ? AppTheme.lightTheme.colorScheme.error
                          : AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _testText.isNotEmpty ? _simulateTranslation : null,
                    icon: CustomIconWidget(
                      iconName: 'translate',
                      color: _testText.isNotEmpty
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 5.w,
                    ),
                    label: const Text('Translate'),
                  ),
                ),
              ],
            ),

            if (_translatedText.isNotEmpty) ...[
              SizedBox(height: 3.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.successColor(true).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.successColor(true).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          color: AppTheme.successColor(true),
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Translation Result',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.successColor(true),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _isPlaying ? null : _playTranslation,
                          child: Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: CustomIconWidget(
                              iconName: _isPlaying ? 'pause' : 'volume_up',
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 4.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      _translatedText,
                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _textController.dispose();
    super.dispose();
  }
}