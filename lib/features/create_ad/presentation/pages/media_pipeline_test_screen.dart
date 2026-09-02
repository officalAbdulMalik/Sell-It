import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/utils/media_format.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/media_test_section.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_audio_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_config_selector.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_frame_viewer_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_frames_grid.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_progress_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_test/pipeline_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Developer screen that runs the full on-device media pipeline and shows all
/// three outputs — compressed video, extracted audio and the captured frames
/// — without calling any API.
class MediaPipelineTestScreen extends StatelessWidget {
  const MediaPipelineTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PrepareMediaBloc>(
      create: (_) => sl<PrepareMediaBloc>(),
      child: const _MediaPipelineTestView(),
    );
  }
}

class _MediaPipelineTestView extends StatefulWidget {
  const _MediaPipelineTestView();

  @override
  State<_MediaPipelineTestView> createState() => _MediaPipelineTestViewState();
}

class _MediaPipelineTestViewState extends State<_MediaPipelineTestView> {
  final ImagePicker _picker = ImagePicker();

  MediaPipelineConfig _config = const MediaPipelineConfig();
  bool _showOriginalVideo = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 60),
      );
      if (video == null || !mounted) return;

      setState(() => _showOriginalVideo = false);
      context.read<PrepareMediaBloc>().add(
        PrepareMediaStarted(sourcePath: video.path, config: _config),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open the picker: $error')));
    }
  }

  Future<void> _shareOutputs(MediaPipelineResult result) async {
    final files = <XFile>[
      XFile(result.compressedVideoPath),
      if (result.audio != null) XFile(result.audio!.path),
      ...result.frames.map((frame) => XFile(frame.path)),
    ];

    try {
      await SharePlus.instance.share(
        ShareParams(files: files, text: 'Media pipeline output'),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not share: $error')));
    }
  }

  void _openFrame(MediaPipelineResult result, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PipelineFrameViewerScreen(
          frames: result.frames,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomAppBar(title: 'Media Pipeline Test'),
      body: SafeArea(
        child: BlocConsumer<PrepareMediaBloc, PrepareMediaState>(
          listener: (context, state) {
            if (state is PrepareMediaFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 680.sp),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.sp),
                  child: _buildBody(context, state),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PrepareMediaState state) {
    if (state is PrepareMediaInProgress) {
      return PipelineProgressCard(
        stage: state.stage,
        percent: state.percent,
        stagePercent: state.stagePercent,
        onCancel: () => context.read<PrepareMediaBloc>().add(
          const PrepareMediaCancelRequested(),
        ),
      );
    }

    if (state is PrepareMediaReady) {
      return _buildResults(context, state.result);
    }

    return _buildPicker(context, state);
  }

  Widget _buildPicker(BuildContext context, PrepareMediaState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state is PrepareMediaFailure)
          _NoticeCard(
            message: state.message,
            background: AppColors.errorBgColor,
            foreground: AppColors.errorTextColor,
          ),
        if (state is PrepareMediaCancelled)
          const _NoticeCard(
            message: 'Processing was cancelled. Pick a video to try again.',
            background: AppColors.yellowColor,
            foreground: AppColors.orangeColor,
          ),
        MediaTestSection(
          title: 'Pipeline settings',
          subtitle: 'Everything runs on the device. No API is called.',
          child: PipelineConfigSelector(
            config: _config,
            onChanged: (next) => setState(() => _config = next),
          ),
        ),
        MediaTestSection(
          title: 'Pick a video',
          subtitle: 'Up to 60 seconds',
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: Icon(
                    Icons.videocam_outlined,
                    size: 20.sp,
                    color: AppColors.whiteColor,
                  ),
                  label: Text(
                    'Record a video',
                    style: AppTextStyles.buttonText4.copyWith(
                      color: AppColors.whiteColor,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 14.sp),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: Icon(
                    Icons.photo_library_outlined,
                    size: 20.sp,
                    color: AppColors.blackTextColor,
                  ),
                  label: Text(
                    'Choose from library',
                    style: AppTextStyles.buttonText4.copyWith(
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.whiteColor,
                    side: const BorderSide(color: AppColors.ScrollColor),
                    padding: EdgeInsets.symmetric(vertical: 14.sp),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context, MediaPipelineResult result) {
    final videoPath = _showOriginalVideo
        ? result.originalVideoPath
        : result.compressedVideoPath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PipelineSummaryCard(result: result),

        // ── 1. Compressed video ────────────────────────────────────────────
        MediaTestSection(
          title: 'Video',
          subtitle: _showOriginalVideo
              ? 'Playing the untouched original'
              : 'Playing the compressed file',
          child: Column(
            children: [
              _SegmentedToggle(
                left: 'Compressed (${MediaFormat.bytes(result.output.sizeBytes)})',
                right: 'Original (${MediaFormat.bytes(result.source.sizeBytes)})',
                isRightSelected: _showOriginalVideo,
                onChanged: (showOriginal) =>
                    setState(() => _showOriginalVideo = showOriginal),
              ),
              SizedBox(height: 12.sp),
              AppVideoPlayer(
                key: ValueKey(videoPath),
                videoPath: videoPath,
                height: 220.sp,
              ),
            ],
          ),
        ),

        // ── 2. Audio ───────────────────────────────────────────────────────
        PipelineAudioCard(
          audio: result.audio,
          skippedReason: result.audioSkippedReason,
        ),

        // ── 3. Frames ──────────────────────────────────────────────────────
        MediaTestSection(
          title: 'Frames',
          subtitle:
              '${result.frames.length} evenly spaced captures · tap to view full size',
          child: PipelineFramesGrid(
            frames: result.frames,
            onFrameTap: (index) => _openFrame(result, index),
          ),
        ),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _shareOutputs(result),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.whiteColor,
                  side: const BorderSide(color: AppColors.ScrollColor),
                  padding: EdgeInsets.symmetric(vertical: 14.sp),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Export files',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: ElevatedButton(
                onPressed: () => context.read<PrepareMediaBloc>().add(
                  const PrepareMediaReset(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 14.sp),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Run again',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.sp),
      ],
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  final String left;
  final String right;
  final bool isRightSelected;
  final ValueChanged<bool> onChanged;

  const _SegmentedToggle({
    required this.left,
    required this.right,
    required this.isRightSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(child: _segment(left, !isRightSelected, () => onChanged(false))),
          Expanded(child: _segment(right, isRightSelected, () => onChanged(true))),
        ],
      ),
    );
  }

  Widget _segment(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 8.sp),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.whiteColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.descriptions2.copyWith(
            color: isSelected
                ? AppColors.stepperTextColor
                : AppColors.textColor7D828F,
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final String message;
  final Color background;
  final Color foreground;

  const _NoticeCard({
    required this.message,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16.sp),
      padding: EdgeInsets.all(14.sp),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        message,
        style: AppTextStyles.descriptions2.copyWith(color: foreground),
      ),
    );
  }
}
