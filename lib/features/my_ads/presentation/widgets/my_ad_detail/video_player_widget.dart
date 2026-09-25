import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/configs/routes/route_observer.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final String? thumbnailUrl;
  final bool autoPlay;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.thumbnailUrl,
    this.autoPlay = true,
  });

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isError = false;
  ModalRoute<dynamic>? _subscribedRoute;

  void _listener() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != _subscribedRoute) {
      if (_subscribedRoute != null) {
        routeObserver.unsubscribe(this);
      }
      _subscribedRoute = modalRoute;
      if (modalRoute != null) {
        routeObserver.subscribe(this, modalRoute);
      }
    }
  }

  @override
  void didPushNext() {
    _controller?.pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _controller?.pause();
    }
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposeController();
      _initController();
    }
  }

  void _disposeController() {
    if (_controller != null) {
      try {
        _controller!.removeListener(_listener);
        _controller!.pause();
        _controller!.dispose();
      } catch (_) {}
      _controller = null;
    }
    _isInitialized = false;
    _isError = false;
  }

  @override
  void dispose() {
    if (_subscribedRoute != null) {
      routeObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  Future<void> _initController() async {
    final rawUrl = widget.videoUrl.trim();
    if (rawUrl.isEmpty) {
      if (mounted) setState(() => _isError = true);
      return;
    }

    final resolvedUrl = ApiUrl.resolveUrl(rawUrl);
    final uri = Uri.tryParse(resolvedUrl);
    if (uri == null) {
      if (mounted) setState(() => _isError = true);
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      _controller!.setVolume(1.0);
      _controller!.setLooping(true);
      _controller!.addListener(_listener);
      if (widget.autoPlay) {
        await _controller!.play();
      }
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isError = false;
        });
      }
    } catch (e) {
      debugPrint('VideoPlayerWidget: Error initializing $resolvedUrl: $e');
      try {
        await controller.dispose();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _isError = true;
          _isInitialized = false;
        });
      }
    }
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
    final resolvedThumb =
        widget.thumbnailUrl != null && widget.thumbnailUrl!.isNotEmpty
            ? ApiUrl.resolveUrl(widget.thumbnailUrl!)
            : '';

    if (_isError || (!_isInitialized && _controller == null)) {
      if (!_isError && !_isInitialized) {
        // Loading state: Show thumbnail if available with spinner overlay
        return ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              if (resolvedThumb.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: resolvedThumb,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.bgColor,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 40.sp,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                )
              else
                Container(color: AppColors.bgColor),
              Center(
                child: Container(
                  padding: EdgeInsets.all(12.sp),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 24.sp,
                    height: 24.sp,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Error state: Show thumbnail image if available
      return ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: resolvedThumb.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: resolvedThumb,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.bgColor,
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 40.sp,
                    color: AppColors.cardLightTextColor,
                  ),
                ),
              )
            : Container(
                color: AppColors.bgColor,
                child: Center(
                  child: Icon(
                    Icons.videocam_off_outlined,
                    size: 40.sp,
                    color: AppColors.cardLightTextColor,
                  ),
                ),
              ),
      );
    }

    final controller = _controller!;
    final position = controller.value.position;
    final duration = controller.value.duration;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width > 0
                    ? controller.value.size.width
                    : 16,
                height: controller.value.size.height > 0
                    ? controller.value.size.height
                    : 9,
                child: VideoPlayer(controller),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                controller.value.isPlaying
                    ? controller.pause()
                    : controller.play();
              },
              child: Container(
                color: Colors.black.withValues(
                  alpha: controller.value.isPlaying ? 0.0 : 0.3,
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
          if (!controller.value.isPlaying)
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
                        trackHeight:
                            Responsive.isTablet(context) ? 3.5.sp : 2.sp,
                        thumbShape: RoundSliderThumbShape(
                          enabledThumbRadius:
                              Responsive.isTablet(context) ? 6.r : 5.r,
                          elevation: 0,
                        ),
                        overlayShape: RoundSliderOverlayShape(
                          overlayRadius:
                              Responsive.isTablet(context) ? 12.r : 10.r,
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
                          controller.seekTo(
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
                          controller.value.isPlaying
                              ? controller.pause()
                              : controller.play();
                        },
                        child: Icon(
                          controller.value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: Responsive.isTablet(context) ? 24.sp : 22.sp,
                        ),
                      ),
                      SizedBox(
                        width: Responsive.isTablet(context) ? 12.sp : 9.sp,
                      ),
                      GestureDetector(
                        onTap: () {
                          controller.setVolume(
                            controller.value.volume > 0 ? 0 : 1,
                          );
                        },
                        child: Icon(
                          controller.value.volume > 0
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: Colors.white,
                          size: Responsive.isTablet(context) ? 24.sp : 22.sp,
                        ),
                      ),
                      SizedBox(
                        width: Responsive.isTablet(context) ? 12.sp : 9.sp,
                      ),
                      Flexible(
                        child: Text(
                          '${_formatDuration(position)} / ${_formatDuration(duration)}',
                          style: AppTextStyles.cardText.copyWith(
                            color: Colors.white,
                            fontSize: Responsive.isTablet(context)
                                ? 13.sp
                                : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () async {
                          final positionBeforeFullscreen =
                              controller.value.position;
                          controller.pause();

                          await Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => _FullscreenVideoPage(
                                videoUrl: widget.videoUrl,
                                startPosition: positionBeforeFullscreen,
                              ),
                            ),
                          );

                          controller.seekTo(positionBeforeFullscreen);
                          if (widget.autoPlay) {
                            controller.play();
                          }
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
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    final resolvedUrl = ApiUrl.resolveUrl(widget.videoUrl);
    final uri = Uri.tryParse(resolvedUrl);
    if (uri != null) {
      final controller = VideoPlayerController.networkUrl(uri);
      controller.initialize().then((_) {
        if (!mounted) {
          controller.dispose();
          return;
        }
        _controller = controller;
        _controller!.seekTo(widget.startPosition);
        _controller!.setLooping(true);
        _controller!.play();
        _controller!.addListener(_listener);
        setState(() => _isInitialized = true);
      }).catchError((e) {
        debugPrint('Fullscreen video error: $e');
      });
    }
  }

  void _listener() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.removeListener(_listener);
      _controller!.dispose();
    }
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
    final controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_isInitialized && controller != null)
              Center(
                child: AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
              )
            else
              const CircularProgressIndicator(color: Colors.white),

            // Tap anywhere to play/pause
            if (_isInitialized && controller != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.value.isPlaying
                      ? controller.pause()
                      : controller.play(),
                ),
              ),

            // Controls bar at the bottom
            if (_isInitialized && controller != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VideoProgressIndicator(
                      controller,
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
                          onTap: () => controller.value.isPlaying
                              ? controller.pause()
                              : controller.play(),
                          child: Icon(
                            controller.value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => controller.setVolume(
                            controller.value.volume > 0 ? 0 : 1,
                          ),
                          child: Icon(
                            controller.value.volume > 0
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_fmt(controller.value.position)} / ${_fmt(controller.value.duration)}',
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
