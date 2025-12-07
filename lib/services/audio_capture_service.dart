import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';

/// Audio Capture Service for capturing microphone audio for STT
class AudioCaptureService {
  static final AudioCaptureService _instance = AudioCaptureService._internal();
  factory AudioCaptureService() => _instance;
  AudioCaptureService._internal();

  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  StreamSubscription<Uint8List>? _audioStreamSubscription;

  // Callbacks
  Function(Uint8List)? onAudioData;

  /// Check and request microphone permission
  Future<bool> checkPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Start capturing audio
  Future<void> startCapture({
    Function(Uint8List)? onData,
  }) async {
    if (_isRecording) {
      debugPrint('Audio capture already started');
      return;
    }

    // Check permission
    final hasPermission = await checkPermission();
    if (!hasPermission) {
      throw Exception('Microphone permission denied');
    }

    try {
      // Configure recorder for 16kHz, 16-bit, mono PCM
      // Note: record package may not support all formats directly
      // We'll use the default format and convert if needed

      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      _audioStreamSubscription = stream.listen(
        (data) {
          onData?.call(data);
          onAudioData?.call(data);
        },
        onError: (error) {
          debugPrint('Audio capture error: $error');
        },
      );

      _isRecording = true;
      debugPrint('Audio capture started');
    } catch (e) {
      debugPrint('Error starting audio capture: $e');
      rethrow;
    }
  }

  /// Stop capturing audio
  Future<void> stopCapture() async {
    if (!_isRecording) {
      return;
    }

    try {
      await _audioStreamSubscription?.cancel();
      await _recorder.stop();
      _isRecording = false;
      debugPrint('Audio capture stopped');
    } catch (e) {
      debugPrint('Error stopping audio capture: $e');
    }
  }

  /// Check if recording
  bool get isRecording => _isRecording;

  /// Dispose resources
  Future<void> dispose() async {
    await stopCapture();
    await _recorder.dispose();
  }
}
