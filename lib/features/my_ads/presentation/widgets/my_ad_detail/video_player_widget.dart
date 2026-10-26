import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/image_cache_key.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/services/video_cache_manager.dart';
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

  static final Set<VideoPlayerWidgetState> _activeInstances = {};

  /// Pauses every player while something covers it (edit / promote page…).
  /// Unlike the user tapping pause, this is a temporary hold: [resumeAll]
  /// restarts the players that were playing when it was called.
  static void pauseAll() {
    for (final state in _activeInstances) {
      state._hold();
    }
  }

  /// Releases a [pauseAll] hold; players the user paused stay paused.
  static void resumeAll() {
    for (final state in _activeInstances) {
      state._release();
    }
  }

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isError = false;
  bool _isRouteActive = true;
  bool _isUserPaused = false;
  bool _isDisposed = false;
  ModalRoute<dynamic>? _subscribedRoute;

  bool _lastPlaying = false;
  bool _lastBuffering = false;
  bool _lastEnded = false;

  void _listener() {
    if (!mounted || _controller == null) return;
    final v = _controller!.value;
    final playing = v.isPlaying;
    final buffering = v.isBuffering;
    final ended = v.position >= v.duration && v.duration > Duration.zero;

    if (playing && _isUserPaused) {
      _isUserPaused = false;
    }

    if (playing != _lastPlaying ||
        buffering != _lastBuffering ||
        ended != _lastEnded) {
      _lastPlaying = playing;
      _lastBuffering = buffering;
      _lastEnded = ended;
      setState(() {});
    }
  }

  void pause() {
    _isUserPaused = true;
    try {
      if (_controller != null && _controller!.value.isPlaying) {
        _controller!.pause();
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  /// Set by [VideoPlayerWidget.pauseAll]; blocks autoplay until released.
  bool _isHeld = false;
  bool _playOnRelease = false;

  void _hold() {
    if (_isHeld) return;
    _isHeld = true;
    final c = _controller;
    // Not initialized yet: it would have autoplayed, so resume to that.
    _playOnRelease = c != null
        ? c.value.isPlaying
        : (widget.autoPlay && !_isUserPaused);
    try {
      if (c != null && c.value.isPlaying) c.pause();
    } catch (_) {}
  }

  void _release() {
    if (!_isHeld) return;
    _isHeld = false;
    if (_playOnRelease && !_isUserPaused && _isRouteActive && mounted) {
      try {
        _controller?.play();
      } catch (_) {}
    }
    _playOnRelease = false;
  }

  void play() {
    _isUserPaused = false;
    try {
      if (_controller != null && !_controller!.value.isPlaying) {
        _controller!.play();
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    VideoPlayerWidget._activeInstances.add(this);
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
    _isRouteActive = false;
    try {
      _controller?.pause();
    } catch (_) {}
  }

  @override
  void didPopNext() {
    _isRouteActive = true;
    if (widget.autoPlay &&
        !_isUserPaused &&
        !_isHeld &&
        _controller != null &&
        !_controller!.value.isPlaying) {
      try {
        _controller!.play();
      } catch (_) {}
    }
  }

  @override
  void didPop() {
    _isRouteActive = false;
    pause();
    try {
      _controller?.setVolume(0.0);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      try {
        _controller?.pause();
      } catch (_) {}
    } else if (state == AppLifecycleState.resumed &&
        _isRouteActive &&
        !_isUserPaused &&
        !_isHeld &&
        widget.autoPlay) {
      try {
        if (_controller != null && !_controller!.value.isPlaying) {
          _controller!.play();
        }
      } catch (_) {}
    }
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldResolved = ApiUrl.resolveUrl(oldWidget.videoUrl);
    final newResolved = ApiUrl.resolveUrl(widget.videoUrl);
    if (oldResolved != newResolved) {
      _disposeController();
      _initController();
    }
  }

  void _disposeController() {
    if (_controller != null) {
      try {
        _controller!.removeListener(_listener);
        _controller!.pause();
        _controller!.setVolume(0.0);
        _controller!.dispose();
      } catch (_) {}
      _controller = null;
    }
    _isInitialized = false;
    _isError = false;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _isRouteActive = false;
    VideoPlayerWidget._activeInstances.remove(this);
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

    VideoCacheManager().evictUrl(rawUrl);

    final resolvedUrl = ApiUrl.resolveUrl(rawUrl);
    final uri = Uri.tryParse(resolvedUrl);
    if (uri == null) {
      if (mounted) setState(() => _isError = true);
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    try {
      await controller.initialize();
      if (!mounted || !_isRouteActive || _isDisposed) {
        try {
          await controller.pause();
          await controller.setVolume(0.0);
          await controller.dispose();
        } catch (_) {}
        return;
      }
      _controller = controller;
      _controller!.setVolume(1.0);
      _controller!.setLooping(true);
      _controller!.addListener(_listener);
      final isTopRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (widget.autoPlay &&
          !_isUserPaused &&
          !_isHeld &&
          _isRouteActive &&
          isTopRoute) {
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
        await controller.pause();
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
                  cacheKey: imageCacheKey(resolvedThumb),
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
                cacheKey: imageCacheKey(resolvedThumb),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Video Frame ─────────────────────────────────────────────────
          Positioned.fill(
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

          // ── Background Tap to toggle play/pause ──────────────────────────
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                controller.value.isPlaying ? pause() : play();
              },
              child: Container(
                color: Colors.black.withValues(
                  alpha: controller.value.isPlaying ? 0.0 : 0.3,
                ),
              ),
            ),
          ),

          // ── Dark gradient overlay at the bottom ──────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 70.sp,
            child: IgnorePointer(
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
          ),

          // ── Centre Play / Buffering icon ──────────────────────────────
          // Display only: taps fall through to the background toggle above.
          // Without IgnorePointer the icon's circle swallowed the tap, so
          // tapping the centre play button did nothing.
          IgnorePointer(
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (_, value, __) {
                if (value.isBuffering) {
                  return Center(
                    child: SizedBox(
                      width: 36.sp,
                      height: 36.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(
                          Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  );
                }
                if (!value.isPlaying) {
                  return Center(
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
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),

          // ── Controls bar ───────────────────────────────────────────────
          Positioned(
            bottom: 10.sp,
            left: 10.sp,
            right: 10.sp,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap:
                  () {}, // Prevent taps in controls area from triggering video play/pause
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final position = value.position;
                  final duration = value.duration;
                  final progress = duration.inMilliseconds > 0
                      ? (position.inMilliseconds / duration.inMilliseconds)
                            .clamp(0.0, 1.0)
                      : 0.0;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Seek bar
                      _SeekBar(controller: controller, progress: progress),
                      SizedBox(height: 4.sp),
                      // Play · Volume · Time · Fullscreen row
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              controller.value.isPlaying ? pause() : play();
                            },
                            child: Icon(
                              value.isPlaying ? Icons.pause : Icons.play_arrow,
                              color: AppColors.whiteColor,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 7.sp),
                          GestureDetector(
                            onTap: () {
                              controller.setVolume(value.volume > 0 ? 0 : 1);
                            },
                            child: Icon(
                              value.volume > 0
                                  ? Icons.volume_up
                                  : Icons.volume_off,
                              color: AppColors.whiteColor,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 8.sp),
                          Text(
                            '${_formatDuration(position)} / ${_formatDuration(duration)}',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => _handleToggleFullScreen(controller),
                            child: Container(
                              padding: EdgeInsets.all(4.sp),
                              color: Colors.transparent, // expand hit area
                              child: Icon(
                                Icons.fullscreen,
                                color: AppColors.whiteColor,
                                size: 20.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleToggleFullScreen(VideoPlayerController controller) async {
    final wasPlaying = controller.value.isPlaying;
    final positionBeforeFullscreen = controller.value.position;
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
    if (widget.autoPlay && !_isUserPaused && wasPlaying) {
      controller.play();
    }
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

  void _seekToPosition(Offset localPosition) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final ratio = _clampedRatio(localPosition, box.size.width);
    final duration = widget.controller.value.duration;
    if (duration <= Duration.zero) return;
    final target = duration * ratio;
    widget.controller.seekTo(target);
    widget.controller.play();
  }

  void _onDragStart(DragStartDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final ratio = _clampedRatio(details.localPosition, box.size.width);
    setState(() => _dragProgress = ratio);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final ratio = _clampedRatio(details.localPosition, box.size.width);
    setState(() => _dragProgress = ratio);
  }

  void _onDragEnd(DragEndDetails _) {
    if (_dragProgress == null) return;
    final duration = widget.controller.value.duration;
    if (duration > Duration.zero) {
      final target = duration * _dragProgress!;
      widget.controller.seekTo(target);
      widget.controller.play();
    }
    setState(() => _dragProgress = null);
  }

  @override
  Widget build(BuildContext context) {
    final p = _displayProgress;
    final isDragging = _dragProgress != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onTapDown: (details) => _seekToPosition(details.localPosition),
      onTap:
          () {}, // Absorbs tap completely so background video never toggles pause
      child: SizedBox(
        height: 24.sp, // generous touch target
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Track background
            Container(
              height: 3.sp,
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
                  height: 3.sp,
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
      controller
          .initialize()
          .then((_) {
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
          })
          .catchError((e) {
            debugPrint('Fullscreen video error: $e');
          });
    }
  }

  bool _lastPlaying = false;
  bool _lastBuffering = false;
  bool _lastEnded = false;

  void _listener() {
    if (!mounted || _controller == null) return;
    final v = _controller!.value;
    final playing = v.isPlaying;
    final buffering = v.isBuffering;
    final ended = v.position >= v.duration && v.duration > Duration.zero;

    if (playing != _lastPlaying ||
        buffering != _lastBuffering ||
        ended != _lastEnded) {
      _lastPlaying = playing;
      _lastBuffering = buffering;
      _lastEnded = ended;
      setState(() {});
    }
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
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            // Tap anywhere to play/pause
            if (_isInitialized && controller != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.value.isPlaying
                      ? controller.pause()
                      : controller.play(),
                  child: Container(
                    color: Colors.black.withValues(
                      alpha: controller.value.isPlaying ? 0.0 : 0.3,
                    ),
                  ),
                ),
              ),

            // Bottom gradient
            if (_isInitialized && controller != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 80.sp,
                child: IgnorePointer(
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
              ),

            // Centre Play / Buffering icon (display only, taps fall through)
            if (_isInitialized && controller != null)
              IgnorePointer(
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (_, value, __) {
                    if (value.isBuffering) {
                      return Center(
                        child: SizedBox(
                          width: 36.sp,
                          height: 36.sp,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(
                              Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      );
                    }
                    if (!value.isPlaying) {
                      return Center(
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
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),

            // Controls bar at the bottom
            if (_isInitialized && controller != null)
              Positioned(
                bottom: 12.sp,
                left: 12.sp,
                right: 12.sp,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      final position = value.position;
                      final duration = value.duration;
                      final progress = duration.inMilliseconds > 0
                          ? (position.inMilliseconds / duration.inMilliseconds)
                                .clamp(0.0, 1.0)
                          : 0.0;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SeekBar(controller: controller, progress: progress),
                          SizedBox(height: 4.sp),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => controller.value.isPlaying
                                    ? controller.pause()
                                    : controller.play(),
                                child: Icon(
                                  value.isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  color: AppColors.whiteColor,
                                  size: 20.sp,
                                ),
                              ),
                              SizedBox(width: 7.sp),
                              GestureDetector(
                                onTap: () {
                                  controller.setVolume(
                                    value.volume > 0 ? 0 : 1,
                                  );
                                },
                                child: Icon(
                                  value.volume > 0
                                      ? Icons.volume_up
                                      : Icons.volume_off,
                                  color: AppColors.whiteColor,
                                  size: 20.sp,
                                ),
                              ),
                              SizedBox(width: 8.sp),
                              Text(
                                '${_fmt(position)} / ${_fmt(duration)}',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10.sp,
                                  color: AppColors.whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: EdgeInsets.all(4.sp),
                                  color: Colors.transparent,
                                  child: Icon(
                                    Icons.fullscreen_exit,
                                    color: AppColors.whiteColor,
                                    size: 20.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

            // Close button at top-left
            Positioned(
              top: 12.sp,
              left: 12.sp,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: EdgeInsets.all(6.sp),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20.sp,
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
