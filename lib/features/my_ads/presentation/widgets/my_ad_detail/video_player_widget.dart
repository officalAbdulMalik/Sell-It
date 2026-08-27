import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:video_player/video_player.dart';

import 'package:cell_it/core/utils/responsive.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  void _listener() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    // Owns this controller outright rather than sharing the app-wide
    // VideoCacheManager cache — this is the main content player on the ad
    // detail screen, and sharing a decoder/texture with a feed card showing
    // the same URL let two widgets drive one native MediaCodec instance at
    // once, crashing with a native SIGABRT when navigating back and forth.
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    );
    controller.initialize().then((_) {
      if (!mounted) {
        controller.dispose();
        return;
      }
      _controller = controller;
      _controller.setVolume(1.0);
      _controller.addListener(_listener);
      setState(() {
        _isInitialized = true;
      });
    });
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _controller.removeListener(_listener);
      _controller.dispose();
    }
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return '${duration.inHours}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 200.sp,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final position = _controller.value.position;
    final duration = _controller.value.duration;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              },
              child: Container(
                color: Colors.black.withValues(
                  alpha: _controller.value.isPlaying ? 0.0 : 0.3,
                ),
              ),
            ),
          ),
          // Gradient at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: 80.sp,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.70),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!_controller.value.isPlaying)
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: Responsive.isTablet(context) ? 30.sp : 40.sp,
                ),
                child: Container(
                  width: Responsive.isTablet(context) ? 56.sp : 52.sp,
                  height: Responsive.isTablet(context) ? 56.sp : 52.sp,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.whiteColor.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.playShadowColor.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 32,
                        spreadRadius: 0,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.whiteColor,
                    size: Responsive.isTablet(context) ? 32.sp : 30.sp,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: Responsive.isTablet(context) ? 12.sp : 10.sp,
            left: Responsive.isTablet(context) ? 16.sp : 14.sp,
            right: Responsive.isTablet(context) ? 16.sp : 14.sp,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: Responsive.isTablet(context) ? 4.sp : 6.sp,
                    horizontal: Responsive.isTablet(context) ? 4.sp : 13.sp,
                  ),
                  child: SizedBox(
                    height: Responsive.isTablet(context) ? 20.sp : 16.sp,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: Responsive.isTablet(context) ? 3.5.sp : 2.sp,
                        thumbShape: RoundSliderThumbShape(
                          enabledThumbRadius: Responsive.isTablet(context) ? 6.r : 5.r,
                          elevation: 0,
                        ),
                        overlayShape: RoundSliderOverlayShape(
                          overlayRadius: Responsive.isTablet(context) ? 12.r : 10.r,
                        ),
                        activeTrackColor: AppColors.stepperTextColor,
                        inactiveTrackColor: AppColors.whiteColor.withValues(
                          alpha: 0.25,
                        ),
                        thumbColor: AppColors.whiteColor,
                      ),
                      child: Slider(
                        value: position.inMilliseconds.toDouble().clamp(
                          0.0,
                          duration.inMilliseconds.toDouble() > 0
                              ? duration.inMilliseconds.toDouble()
                              : 1.0,
                        ),
                        min: 0.0,
                        max: duration.inMilliseconds.toDouble() > 0
                            ? duration.inMilliseconds.toDouble()
                            : 1.0,
                        onChanged: (value) {
                          _controller.seekTo(
                            Duration(milliseconds: value.toInt()),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Responsive.isTablet(context) ? 4.sp : 7.sp),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.isTablet(context) ? 6.sp : 10.sp,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play();
                        },
                        child: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: Responsive.isTablet(context) ? 24.sp : 22.sp,
                        ),
                      ),
                      SizedBox(width: Responsive.isTablet(context) ? 12.sp : 9.sp),
                      GestureDetector(
                        onTap: () {
                          _controller.setVolume(
                            _controller.value.volume > 0 ? 0 : 1,
                          );
                        },
                        child: Icon(
                          _controller.value.volume > 0
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: Colors.white,
                          size: Responsive.isTablet(context) ? 24.sp : 22.sp,
                        ),
                      ),
                      SizedBox(width: Responsive.isTablet(context) ? 12.sp : 9.sp),
                      Flexible(
                        child: Text(
                          '${_formatDuration(position)} / ${_formatDuration(duration)}',
                          style: AppTextStyles.cardText.copyWith(
                            color: Colors.white,
                            fontSize: Responsive.isTablet(context) ? 13.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () async {
                          // Pause inline player before going fullscreen.
                          final positionBeforeFullscreen =
                              _controller.value.position;
                          _controller.pause();

                          // rootNavigator: true pushes ABOVE the tab bar
                          // (escapes the nested PersistentTabView navigator).
                          await Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => _FullscreenVideoPage(
                                videoUrl: widget.videoUrl,
                                startPosition: positionBeforeFullscreen,
                              ),
                            ),
                          );

                          // Resume inline player from where fullscreen left off.
                          _controller.seekTo(positionBeforeFullscreen);
                        },
                        child: Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                          size: Responsive.isTablet(context) ? 26.sp : 22.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fullscreen video page ─────────────────────────────────────────────────────

class _FullscreenVideoPage extends StatefulWidget {
  final String videoUrl;
  final Duration startPosition;

  const _FullscreenVideoPage({
    required this.videoUrl,
    required this.startPosition,
  });

  @override
  State<_FullscreenVideoPage> createState() => _FullscreenVideoPageState();
}

class _FullscreenVideoPageState extends State<_FullscreenVideoPage> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        _controller.seekTo(widget.startPosition);
        _controller.play();
        setState(() => _isInitialized = true);
      });
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
              )
            else
              const CircularProgressIndicator(color: Colors.white),

            // Tap anywhere to play/pause
            if (_isInitialized)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play(),
                ),
              ),

            // Controls bar at the bottom
            if (_isInitialized)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VideoProgressIndicator(
                      _controller,
                      allowScrubbing: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      colors: VideoProgressColors(
                        playedColor: AppColors.stepperTextColor,
                        bufferedColor: Colors.grey.withValues(alpha: 0.5),
                        backgroundColor: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play(),
                          child: Icon(
                            _controller.value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _controller.setVolume(
                            _controller.value.volume > 0 ? 0 : 1,
                          ),
                          child: Icon(
                            _controller.value.volume > 0
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_fmt(_controller.value.position)} / ${_fmt(_controller.value.duration)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(
                            Icons.fullscreen_exit_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Close button at top-left
            Positioned(
              top: 8,
              left: 8,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
