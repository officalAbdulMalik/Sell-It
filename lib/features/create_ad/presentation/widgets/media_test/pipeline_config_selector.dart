import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Lets a tester change the pipeline settings before a run, so the same clip
/// can be compared at 720p and 1080p, with x264 forced, and so on.
class PipelineConfigSelector extends StatelessWidget {
  final MediaPipelineConfig config;
  final ValueChanged<MediaPipelineConfig> onChanged;

  const PipelineConfigSelector({
    super.key,
    required this.config,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Group(
          label: 'Quality',
          options: [
            // Lower CRF = higher quality and a bigger file. 18 is visually
            // lossless, 20 is the shipping default, 23 trades detail for size.
            _Option(
              'Max · 1080p CRF 18',
              config.maxLongSide == 1920 && config.crf == 18,
              () => onChanged(config.copyWith(maxLongSide: 1920, crf: 18)),
            ),
            _Option(
              'High · 1080p CRF 20',
              config.maxLongSide == 1920 && config.crf == 20,
              () => onChanged(config.copyWith(maxLongSide: 1920, crf: 20)),
            ),
            _Option(
              'Small · 720p CRF 23',
              config.maxLongSide == 1280 && config.crf == 23,
              () => onChanged(config.copyWith(maxLongSide: 1280, crf: 23)),
            ),
          ],
        ),
        _Group(
          label: 'Frames',
          options: [
            for (final count in const [6, 8, 12])
              _Option('$count', config.frameCount == count, () {
                onChanged(config.copyWith(frameCount: count));
              }),
          ],
        ),
        _Group(
          label: 'Audio',
          options: [
            _Option(
              'Original copy',
              config.audioMode == AudioExtractionMode.copy,
              () => onChanged(
                config.copyWith(audioMode: AudioExtractionMode.copy),
              ),
            ),
            _Option(
              'Speech 16 kHz',
              config.audioMode == AudioExtractionMode.speech,
              () => onChanged(
                config.copyWith(audioMode: AudioExtractionMode.speech),
              ),
            ),
          ],
        ),
        _Group(
          label: 'Encoder',
          options: [
            _Option(
              'x264 · constant quality',
              config.encoderPreference == VideoEncoderPreference.software,
              () => onChanged(
                config.copyWith(
                  encoderPreference: VideoEncoderPreference.software,
                ),
              ),
            ),
            _Option(
              'Hardware · faster',
              config.encoderPreference == VideoEncoderPreference.auto,
              () => onChanged(
                config.copyWith(encoderPreference: VideoEncoderPreference.auto),
              ),
            ),
          ],
        ),
        _Group(
          label: 'HDR',
          options: [
            _Option(
              'Tone map to SDR',
              config.tonemapHdr,
              () => onChanged(config.copyWith(tonemapHdr: true)),
            ),
            _Option(
              'Leave untouched',
              !config.tonemapHdr,
              () => onChanged(config.copyWith(tonemapHdr: false)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Option {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Option(this.label, this.isSelected, this.onTap);
}

class _Group extends StatelessWidget {
  final String label;
  final List<_Option> options;

  const _Group({required this.label, required this.options});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.cardText),
          SizedBox(height: 6.sp),
          Wrap(
            spacing: 8.sp,
            runSpacing: 8.sp,
            children: options
                .map(
                  (option) => GestureDetector(
                    onTap: option.onTap,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.sp,
                        vertical: 8.sp,
                      ),
                      decoration: BoxDecoration(
                        color: option.isSelected
                            ? AppColors.colorWith10Opacity
                            : AppColors.bgColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: option.isSelected
                              ? AppColors.stepperTextColor
                              : AppColors.borderOutlineColor,
                        ),
                      ),
                      child: Text(
                        option.label,
                        style: AppTextStyles.descriptions2.copyWith(
                          color: option.isSelected
                              ? AppColors.stepperTextColor
                              : AppColors.textColor7D828F,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
