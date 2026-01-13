import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';

/// Voice recording widget with hold-to-record functionality
class VoiceRecorder extends StatefulWidget {
  final Function(String path, String transcript) onRecordingComplete;

  const VoiceRecorder({
    super.key,
    required this.onRecordingComplete,
  });

  @override
  State<VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends State<VoiceRecorder>
    with SingleTickerProviderStateMixin {
  bool _isRecording = false;
  double _recordingProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressEnd: (_) => _stopRecording(),
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          border: Border.all(
            color: _isRecording
                ? AppColors.error
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: _isRecording ? 4 : 2,
          ),
          boxShadow: _isRecording
              ? [
                  BoxShadow(
                    color: AppColors.error.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Progress ring
            if (_isRecording)
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: _recordingProgress,
                  strokeWidth: 4,
                  backgroundColor: Colors.transparent,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.error),
                ),
              ),

            // Center content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isRecording ? Iconsax.microphone5 : Iconsax.microphone,
                  size: 48,
                  color: _isRecording
                      ? AppColors.error
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                )
                    .animate(target: _isRecording ? 1 : 0)
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.2, 1.2),
                    )
                    .then()
                    .scale(
                      begin: const Offset(1.2, 1.2),
                      end: const Offset(1, 1),
                    ),
                const SizedBox(height: 12),
                Text(
                  _isRecording ? 'Recording...' : 'Hold to record',
                  style: TextStyle(
                    color: _isRecording
                        ? AppColors.error
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startRecording() {
    HapticUtils.mediumImpact();
    setState(() {
      _isRecording = true;
      _recordingProgress = 0.0;
    });

    // Simulate recording progress
    _simulateProgress();
  }

  void _stopRecording() {
    HapticUtils.lightImpact();
    setState(() {
      _isRecording = false;
    });

    // TODO: Implement actual recording
    // For now, use mock transcript
    widget.onRecordingComplete(
      '/mock/audio/path.m4a',
      'This is a mock transcription of the voice note.',
    );
  }

  void _simulateProgress() async {
    while (_isRecording && _recordingProgress < 1.0) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted && _isRecording) {
        setState(() {
          _recordingProgress += 0.01;
        });
      }
    }
  }
}

/// Voice playback widget
class VoicePlayer extends StatefulWidget {
  final String audioPath;
  final Duration duration;

  const VoicePlayer({
    super.key,
    required this.audioPath,
    this.duration = const Duration(seconds: 10),
  });

  @override
  State<VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<VoicePlayer> {
  bool _isPlaying = false;
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _togglePlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryStart.withOpacity(0.1),
              ),
              child: Icon(
                _isPlaying ? Iconsax.pause5 : Iconsax.play5,
                color: AppColors.primaryStart,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: LinearProgressIndicator(
              value: _progress,
              backgroundColor:
                  isDark ? AppColors.darkBorder : AppColors.lightBorder,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primaryStart),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(widget.duration),
            style: TextStyle(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _togglePlay() {
    HapticUtils.lightImpact();
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _simulatePlayback();
    }
  }

  void _simulatePlayback() async {
    while (_isPlaying && _progress < 1.0) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted && _isPlaying) {
        setState(() {
          _progress += 0.01;
        });
      }
    }

    if (_progress >= 1.0) {
      setState(() {
        _isPlaying = false;
        _progress = 0.0;
      });
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
