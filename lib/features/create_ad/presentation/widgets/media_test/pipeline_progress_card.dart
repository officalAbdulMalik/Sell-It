import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Live view of the pipeline: overall percentage plus a per-stage checklist,
/// so a tester can see exactly which step is slow on a given device.
class PipelineProgressCard extends StatelessWidget {
  final MediaPipelineStage stage;
  final int percent;
  final int stagePercent;
  final VoidCallback onCancel;

  const PipelineProgressCard({
    super.key,
    required this.stage,
    required this.percent,
    required this.stagePercent,
    required this.onCancel,
  });

  static const List<MediaPipelineStage> _stages = [
    MediaPipelineStage.probing,
    MediaPipelineStage.compressing,
    MediaPipelineStage.extractingFrames,
    MediaPipelineStage.extractingAudio,
    MediaPipelineStage.finalizing,
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _stages.indexOf(stage);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      padding: EdgeInsets.all(20.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Processing on device', style: AppTextStyles.title2),
              ),
              Text(
                '$percent%',
                style: AppTextStyles.title9.copyWith(fontSize: 18.sp),
              ),
            ],
          ),
          SizedBox(height: 14.sp),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8.sp,
              backgroundColor: AppColors.ScrollColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.stepperTextColor,
              ),
            ),
          ),
          SizedBox(height: 18.sp),
          ...List.generate(_stages.length, (index) {
            final item = _stages[index];
            final isDone = index < currentIndex;
            final isActive = index == currentIndex;
            return _StageRow(
              label: item.label,
              isDone: isDone,
              isActive: isActive,
              trailing: isActive && item == MediaPipelineStage.compressing
                  ? '$stagePercent%'
                  : null,
            );
          }),
          SizedBox(height: 8.sp),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onCancel,
              child: Text(
                'Cancel',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.redColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  final String label;
  final bool isDone;
  final bool isActive;
  final String? trailing;

  const _StageRow({
    required this.label,
    required this.isDone,
    required this.isActive,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: Row(
        children: [
          SizedBox(
            width: 20.sp,
            height: 20.sp,
            child: isDone
                ? Icon(
                    Icons.check_circle,
                    size: 20.sp,
                    color: AppColors.greenCheckColor,
                  )
                : isActive
                ? SizedBox(
                    width: 16.sp,
                    height: 16.sp,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.sp,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.stepperTextColor,
                      ),
                    ),
                  )
                : Icon(
                    Icons.circle_outlined,
                    size: 18.sp,
                    color: AppColors.ScrollColor,
                  ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Text(
              label,
              style: isActive
                  ? AppTextStyles.descriptions2
                  : AppTextStyles.descriptions,
            ),
          ),
          if (trailing != null)
            Text(trailing!, style: AppTextStyles.descriptions),
        ],
      ),
    );
  }
}
