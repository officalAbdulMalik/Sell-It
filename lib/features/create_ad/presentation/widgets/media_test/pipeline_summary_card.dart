import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:cell_it/core/utils/media_format.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/media_test_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Before/after numbers for the run: the single most useful thing to look at
/// when judging whether the compression settings are right for a device.
class PipelineSummaryCard extends StatelessWidget {
  final MediaPipelineResult result;

  const PipelineSummaryCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final savedPercent = (result.savedFraction * 100).round();
    final grew = result.bytesSaved < 0;

    return MediaTestSection(
      title: 'Result',
      subtitle: result.compressionSummary,
      trailing: MediaTestBadge(
        label: grew ? 'larger' : '$savedPercent% smaller',
        background: grew
            ? AppColors.errorBgColor
            : AppColors.reactoveColor.withValues(alpha: 0.6),
        foreground: grew ? AppColors.errorTextColor : AppColors.greenColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SizeTile(
                  label: 'Original',
                  size: MediaFormat.bytes(result.source.sizeBytes),
                  detail:
                      '${result.source.resolutionLabel} · '
                      '${result.source.videoCodec} · '
                      '${result.source.frameRate.toStringAsFixed(0)} fps\n'
                      '${MediaFormat.bitrate(result.source.bitrate)}',
                  color: AppColors.textColor7D828F,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.sp),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18.sp,
                  color: AppColors.textColorA6ABB8,
                ),
              ),
              Expanded(
                child: _SizeTile(
                  label: 'Compressed',
                  size: MediaFormat.bytes(result.output.sizeBytes),
                  detail:
                      '${result.output.resolutionLabel} · '
                      '${result.output.videoCodec} · '
                      '${result.output.frameRate.toStringAsFixed(0)} fps\n'
                      '${MediaFormat.bitrate(result.output.bitrate)}',
                  color: AppColors.stepperTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          MediaTestStatRow(
            label: 'Saved',
            value: grew
                ? '${MediaFormat.bytes(-result.bytesSaved)} larger'
                : '${MediaFormat.bytes(result.bytesSaved)} ($savedPercent%)',
            valueColor: grew ? AppColors.errorTextColor : AppColors.greenColor,
          ),
          MediaTestStatRow(
            label: 'Duration',
            value: MediaFormat.duration(result.source.duration),
          ),
          MediaTestStatRow(
            label: 'Rotation',
            value: result.source.rotationDegrees == 0
                ? 'none'
                : '${result.source.rotationDegrees}° (baked into the output)',
          ),
          MediaTestStatRow(
            label: 'Colour',
            value: result.source.isHdr
                ? 'HDR source (${result.source.colorTransfer ?? 'unknown'})'
                : 'SDR (${result.source.colorTransfer ?? 'bt709'})',
          ),
          MediaTestStatRow(
            label: 'Re-encoded',
            value: result.transcoded ? 'yes' : 'no, stream copy only',
          ),
          MediaTestStatRow(
            label: 'Total time',
            value: MediaFormat.elapsed(result.elapsed),
          ),
          SizedBox(height: 4.sp),
          Text('Stage timings', style: AppTextStyles.descriptions2),
          SizedBox(height: 8.sp),
          Wrap(
            spacing: 8.sp,
            runSpacing: 8.sp,
            children: MediaPipelineStage.values
                .where((stage) => result.stageTimings.containsKey(stage.key))
                .map(
                  (stage) => MediaTestBadge(
                    label:
                        '${stage.label} '
                        '${MediaFormat.elapsed(result.stageTimings[stage.key]!)}',
                    background: AppColors.bgColor,
                    foreground: AppColors.textColor7D828F,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SizeTile extends StatelessWidget {
  final String label;
  final String size;
  final String detail;
  final Color color;

  const _SizeTile({
    required this.label,
    required this.size,
    required this.detail,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.cardText),
        SizedBox(height: 4.sp),
        Text(
          size,
          style: AppTextStyles.title2.copyWith(fontSize: 18.sp, color: color),
        ),
        SizedBox(height: 4.sp),
        Text(detail, style: AppTextStyles.cardText3),
      ],
    );
  }
}
