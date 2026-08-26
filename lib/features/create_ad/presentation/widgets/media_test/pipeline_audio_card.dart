import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/utils/media_format.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/media_test_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Plays the audio track the pipeline pulled out of the video, so a tester can
/// confirm it is the real track, at the right length, with nothing missing.
class PipelineAudioCard extends StatefulWidget {
  final ExtractedAudio? audio;
  final String? skippedReason;

  const PipelineAudioCard({super.key, this.audio, this.skippedReason});

  @override
  State<PipelineAudioCard> createState() => _PipelineAudioCardState();
}

class _PipelineAudioCardState extends State<PipelineAudioCard> {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    final audio = widget.audio;
    if (audio == null) return;

    _duration = audio.duration;
    _player.setReleaseMode(ReleaseMode.stop);

    _subscriptions.addAll([
      _player.onDurationChanged.listen((value) {
        if (mounted && value > Duration.zero) {
          setState(() => _duration = value);
        }
      }),
      _player.onPositionChanged.listen((value) {
        if (mounted) setState(() => _position = value);
      }),
      _player.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _hasStarted = false;
            _position = Duration.zero;
          });
        }
      }),
    ]);
  }

  @override
  void didUpdateWidget(covariant PipelineAudioCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audio?.path == widget.audio?.path) return;

    // A different run produced a different file: forget the old playhead,
    // otherwise resume() would carry on playing the previous track.
    _player.stop();
    setState(() {
      _isPlaying = false;
      _hasStarted = false;
      _position = Duration.zero;
      _duration = widget.audio?.duration ?? Duration.zero;
    });
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final audio = widget.audio;
    if (audio == null) return;

    try {
      if (_isPlaying) {
        await _player.pause();
        if (mounted) setState(() => _isPlaying = false);
        return;
      }

      if (_hasStarted) {
        await _player.resume();
      } else {
        await _player.play(DeviceFileSource(audio.path));
        _hasStarted = true;
      }
      if (mounted) setState(() => _isPlaying = true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not play the audio: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = widget.audio;

    if (audio == null) {
      return MediaTestSection(
        title: 'Audio',
        subtitle: 'Extracted from the original video',
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(
            color: AppColors.bgColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            widget.skippedReason ?? 'No audio track was produced.',
            style: AppTextStyles.descriptions,
          ),
        ),
      );
    }

    final maxMillis = _duration.inMilliseconds <= 0
        ? 1.0
        : _duration.inMilliseconds.toDouble();
    final value = _position.inMilliseconds.clamp(0, maxMillis.toInt());

    return MediaTestSection(
      title: 'Audio',
      subtitle: 'Extracted from the original video',
      trailing: MediaTestBadge(
        label: audio.losslessCopy ? 'lossless copy' : 'AAC ${audio.sampleRate}',
        background: audio.losslessCopy
            ? AppColors.reactoveColor.withValues(alpha: 0.6)
            : AppColors.colorWith10Opacity,
        foreground: audio.losslessCopy
            ? AppColors.greenColor
            : AppColors.stepperTextColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
            decoration: BoxDecoration(
              color: AppColors.bgColor,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 44.sp,
                    height: 44.sp,
                    decoration: BoxDecoration(
                      color: AppColors.stepperTextColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.whiteColor,
                      size: 26.sp,
                    ),
                  ),
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3.sp,
                          thumbShape: RoundSliderThumbShape(
                            enabledThumbRadius: 6.sp,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: AppColors.stepperTextColor,
                          inactiveTrackColor: AppColors.ScrollColor,
                          thumbColor: AppColors.stepperTextColor,
                        ),
                        child: Slider(
                          value: value.toDouble(),
                          max: maxMillis,
                          onChanged: (next) async {
                            await _player.seek(
                              Duration(milliseconds: next.round()),
                            );
                            if (mounted) {
                              setState(
                                () => _position = Duration(
                                  milliseconds: next.round(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.sp),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              MediaFormat.duration(_position),
                              style: AppTextStyles.cardText3,
                            ),
                            Text(
                              MediaFormat.duration(_duration),
                              style: AppTextStyles.cardText3,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.sp),
          MediaTestStatRow(
            label: 'File',
            value: '${MediaFormat.bytes(audio.sizeBytes)} · .m4a',
          ),
          MediaTestStatRow(
            label: 'Codec',
            value:
                '${audio.codec} · ${audio.sampleRate} Hz · '
                '${audio.channels == 1 ? 'mono' : '${audio.channels} ch'}',
          ),
        ],
      ),
    );
  }
}
