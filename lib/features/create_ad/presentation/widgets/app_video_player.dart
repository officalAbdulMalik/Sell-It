import 'dart:io';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';

/// A fully functional video player widget.
///
/// Accepts either a local file path [videoPath] or a network [videoUrl].
/// Shows a loading indicator while initializing, a play/pause overlay,
/// a scrub-able seek bar, and time + fullscreen controls — exactly matching
/// the design from the screenshot.
class AppVideoPlayer extends StatefulWidget {
  /// Local file path (e.g. from image_picker). Takes priority over [videoUrl].
  final String? videoPath;

  /// Remote URL. Used only when [videoPath] is null.
  final String? videoUrl;

  /// Fixed display height. Defaults to 200.sp.
  final double? height;

  final bool isFullscreen;
  final Duration? startPosition;
  final bool autoPlay;

  /// Pre-initialized external controller. When supplied the widget skips its
  /// own controller creation and uses this one directly — enabling optimistic
  /// playback where the parent starts buffering before the full data loads.
  /// The caller is responsible for disposing this controller.
  final VideoPlayerController? externalController;

  const AppVideoPlayer({
    super.key,
    this.videoPath,
    this.videoUrl,
    this.height,
    this.isFullscreen = false,
    this.startPosition,
    this.autoPlay = false,
    this.externalController,
  }) : assert(
         externalController != null ||
             videoPath != null ||
             videoUrl != null,
         'Provide either externalController, videoPath or videoUrl',
       );

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isError = false;
  // Whether _controller was supplied externally (we must not dispose it).
  bool _isExternal = false;

  @override
  void initState() {
    super.initState();
    if (widget.externalController != null) {
      _attachExternal(widget.externalController!);
    } else {
      _initController();
    }
  }

  /// Attach an already-initialized controller supplied by the parent.
  void _attachExternal(VideoPlayerController controller) {
    _isExternal = true;
    _controller = controller;
    _isInitialized = controller.value.isInitialized;
    _isError = false;
    controller.addListener(_onControllerUpdate);
    // If it's ready but not yet playing, start it.
    if (_isInitialized && widget.autoPlay && !controller.value.isPlaying) {
      controller.play();
    }
  }

  Future<void> _initController() async {
    try {
      // Owns its controller outright rather than sharing the app-wide
      // VideoCacheManager cache. That cache exists for feed thumbnails
      // (AutoPlayVideoPreview), where many widgets legitimately share one
      // controller per URL; this player is the "main content" video on
      // screens like ad details, and sharing a decoder/texture with a feed
      // card showing the same URL let two widgets drive the same native
      // MediaCodec instance at once — repeatedly opening/closing the ad and
      // toggling playback crashed with a native SIGABRT in MediaCodec_loop.
      final controller = widget.videoPath != null
          ? VideoPlayerController.file(File(widget.videoPath!))
          : VideoPlayerController.networkUrl(
              Uri.parse(ApiUrl.resolveUrl(widget.videoUrl!)),
            );
      await controller.initialize();
      await controller.setVolume(1.0);

      if (!mounted) {
        controller.dispose();
        return;
      }

      _controller = controller;

      if (widget.startPosition != null) {
        await _controller!.seekTo(widget.startPosition!);
      }
      if (widget.autoPlay) {
        _controller!.play();
      }

      // Keep UI in sync when position/playing state changes
      _controller!.addListener(_onControllerUpdate);

      if (mounted) setState(() => _isInitialized = true);
    } catch (_) {
      if (mounted) setState(() => _isError = true);
    }
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  void _togglePlay() {
    if (_controller == null) return;
    try {
      _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
    } catch (_) {}
  }

  void _toggleFullScreen() async {
    if (_controller == null) return;
    if (widget.isFullscreen) {
      Navigator.pop(context, _controller!.value.position);
    } else {
      final wasPlaying = _controller!.value.isPlaying;

      // Pass the already-initialized controller directly so the fullscreen
      // view attaches instantly — no re-buffering, no shimmer flash.
      // _isExternal=true inside the fullscreen widget prevents it from
      // disposing the controller when it pops.
      await Navigator.push<Duration>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: AppColors.blackColor,
            body: SafeArea(
              child: Center(
                child: AppVideoPlayer(
                  videoUrl: widget.videoUrl ?? widget.videoPath,
                  externalController: _controller,
                  height: MediaQuery.of(context).size.height,
                  isFullscreen: true,
                  autoPlay: wasPlaying,
                ),
              ),
            ),
          ),
        ),
      );

      // The controller is shared — position and play state are already
      // in sync when the fullscreen route dismisses. Nothing to reconcile.
    }
  }

  /// Format Duration → "m:ss"
  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.removeListener(_onControllerUpdate);
      // Only dispose the controller if we created it ourselves.
      // External controllers are owned by the parent and must not be
      // disposed here — the parent's dispose() will handle it.
      if (!_isExternal) {
        _controller!.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height ?? 200.sp;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: SizedBox(
        width: double.infinity,
        height: h,
        child: _isError || (_isInitialized && _controller == null)
            ? _ErrorPlaceholder(height: h)
            : !_isInitialized || _controller == null
            ? _LoadingPlaceholder(height: h)
            : _PlayerBody(
                controller: _controller!,
                onTogglePlay: _togglePlay,
                onToggleFullScreen: _toggleFullScreen,
                formatDuration: _formatDuration,
                isFullscreen: widget.isFullscreen,
              ),
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _LoadingPlaceholder extends StatelessWidget {
  final double height;
  const _LoadingPlaceholder({required this.height});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  final double height;
  const _ErrorPlaceholder({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: AppColors.blackColor,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AppColors.redColor, size: 32.sp),
            SizedBox(height: 8.sp),
            Text(
              'Could not load video',
              style: AppTextStyles.cardText.copyWith(
                color: AppColors.whiteColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerBody extends StatelessWidget {
  final VideoPlayerController controller;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleFullScreen;
  final String Function(Duration) formatDuration;
  final bool isFullscreen;

  const _PlayerBody({
    required this.controller,
    required this.onTogglePlay,
    required this.onToggleFullScreen,
    required this.formatDuration,
    required this.isFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final value = controller.value;
    final position = value.position;
    final duration = value.duration;
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: onTogglePlay,
      child: Stack(
        children: [
          // ── Video Frame ─────────────────────────────────────────────────
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),

          // ── Dark gradient overlay at the bottom ──────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 70.sp,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.blackColor.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Centre Play / Pause icon ─────────────────────────────────────
          if (!value.isPlaying)
            Center(
              child: Container(
                padding: EdgeInsets.all(12.sp),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blackColor.withValues(alpha: 0.45),
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: AppColors.whiteColor,
                  size: 30.sp,
                ),
              ),
            ),

          // ── Controls bar ─────────────────────────────────────────────────
          Positioned(
            bottom: 10.sp,
            left: 10.sp,
            right: 10.sp,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Seek bar
                _SeekBar(controller: controller, progress: progress),
                SizedBox(height: 4.sp),
                // Play · Volume · Time · Fullscreen row
                Row(
                  children: [
                    GestureDetector(
                      onTap: onTogglePlay,
                      child: Icon(
                        value.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: AppColors.whiteColor,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 7.sp),
                    GestureDetector(
                      onTap: () {
                        controller.setVolume(
                          controller.value.volume > 0 ? 0 : 1,
                        );
                      },
                      child: Icon(
                        controller.value.volume > 0
                            ? Icons.volume_up
                            : Icons.volume_off,
                        color: AppColors.whiteColor,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Text(
                      '${formatDuration(position)} / ${formatDuration(duration)}',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onToggleFullScreen,
                      child: Container(
                        padding: EdgeInsets.all(4.sp),
                        color: Colors.transparent, // expand hit area
                        child: Icon(
                          isFullscreen
                              ? Icons.fullscreen_exit
                              : Icons.fullscreen,
                          color: AppColors.whiteColor,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin scrub-able seek bar that sits above the controls row.
/// Uses local drag state so the thumb follows the finger instantly
/// and seekTo() is only called once when the drag ends — not on
/// every pixel move.
class _SeekBar extends StatefulWidget {
  final VideoPlayerController controller;
  final double progress;

  const _SeekBar({required this.controller, required this.progress});

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  // While dragging, this overrides the controller's reported progress
  // so the thumb follows the finger without waiting for async seeks.
  double? _dragProgress;

  double get _displayProgress => _dragProgress ?? widget.progress;

  double _clampedRatio(Offset localPosition, double width) {
    return (localPosition.dx / width).clamp(0.0, 1.0);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final ratio = _clampedRatio(details.localPosition, box.size.width);
    setState(() => _dragProgress = ratio);
  }

  void _onDragEnd(DragEndDetails _) {
    if (_dragProgress == null) return;
    final target = widget.controller.value.duration * _dragProgress!;
    widget.controller.seekTo(target);
    setState(() => _dragProgress = null);
  }

  void _onTapUp(TapUpDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final ratio = _clampedRatio(details.localPosition, box.size.width);
    final target = widget.controller.value.duration * ratio;
    widget.controller.seekTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final p = _displayProgress;
    final isDragging = _dragProgress != null;

    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onTapUp: _onTapUp,
      child: SizedBox(
        height: 22.sp, // generous touch target
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Track background
            Container(
              height: 2.sp,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            // Progress fill
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: p,
                child: Container(
                  height: 2.sp,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
            ),
            // Thumb dot — grows while dragging for tactile feedback
            Align(
              alignment: Alignment(p * 2 - 1, 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: isDragging ? 14.sp : 10.sp,
                height: isDragging ? 14.sp : 10.sp,
                decoration: const BoxDecoration(
                  color: AppColors.whiteColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
