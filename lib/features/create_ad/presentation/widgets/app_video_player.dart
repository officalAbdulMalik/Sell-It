import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/services/video_cache_manager.dart';
import 'package:cell_it/configs/routes/route_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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

  /// Optional poster / cover image to show instantly while video is buffering.
  final String? coverImageUrl;

  /// Fixed display height. Defaults to 200.sp.
  final double? height;

  final bool isFullscreen;
  final Duration? startPosition;
  final bool autoPlay;

  /// Whether playback should automatically resume when returning to this route.
  /// Defaults to false so sound doesn't blast unexpectedly when popping a screen.
  final bool autoResumeOnPop;

  /// Pre-initialized external controller. When supplied the widget skips its
  /// own controller creation and uses this one directly — enabling optimistic
  /// playback where the parent starts buffering before the full data loads.
  /// The caller is responsible for disposing this controller.
  final VideoPlayerController? externalController;

  const AppVideoPlayer({
    super.key,
    this.videoPath,
    this.videoUrl,
    this.coverImageUrl,
    this.height,
    this.isFullscreen = false,
    this.startPosition,
    this.autoPlay = false,
    this.autoResumeOnPop = false,
    this.externalController,
  }) : assert(
         externalController != null || videoPath != null || videoUrl != null,
         'Provide either externalController, videoPath or videoUrl',
       );

  static final Set<_AppVideoPlayerState> _activeInstances = {};

  /// Immediately pauses all active AppVideoPlayer instances across the app.
  static void pauseAll() {
    for (final state in _activeInstances) {
      state._autoPlaySuppressed = true;
      state.pause();
    }
  }

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer>
    with RouteAware, WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isError = false;
  // Whether _controller was supplied externally (we must not dispose it).
  bool _isExternal = false;
  bool _isTransitioningToFullscreen = false;
  bool _wasPlayingBeforeRoute = false;
  bool _isRouteActive = true;
  bool _autoPlaySuppressed = false;
  ModalRoute<dynamic>? _subscribedRoute;

  // Cached controller-state snapshots used to throttle rebuilds.
  bool _lastPlaying = false;
  bool _lastBuffering = false;
  bool _lastEnded = false;

  @override
  void initState() {
    super.initState();
    AppVideoPlayer._activeInstances.add(this);
    WidgetsBinding.instance.addObserver(this);
    if (widget.externalController != null) {
      _attachExternal(widget.externalController!);
    } else {
      _initController();
    }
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
  void didUpdateWidget(AppVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalController != oldWidget.externalController) {
      if (_controller != null) {
        _controller!.removeListener(_onControllerUpdate);
        if (!_isExternal) {
          _controller!.dispose();
        }
      }
      if (widget.externalController != null) {
        _attachExternal(widget.externalController!);
      } else {
        _isExternal = false;
        _initController();
      }
    } else {
      final String? oldResolved = oldWidget.videoUrl != null
          ? ApiUrl.resolveUrl(oldWidget.videoUrl!)
          : null;
      final String? newResolved = widget.videoUrl != null
          ? ApiUrl.resolveUrl(widget.videoUrl!)
          : null;
      final bool urlChanged = oldResolved != newResolved;
      final bool pathChanged = widget.videoPath != oldWidget.videoPath;

      if (urlChanged || pathChanged) {
        if (_controller != null) {
          _controller!.removeListener(_onControllerUpdate);
          if (!_isExternal) {
            _controller!.dispose();
          }
        }
        _isExternal = false;
        _initController();
      }
    }
  }

  /// Attach an already-initialized controller supplied by the parent.
  void _attachExternal(VideoPlayerController controller) {
    _isExternal = true;
    _controller = controller;
    _isInitialized = controller.value.isInitialized;
    _isError = false;
    controller.addListener(_onControllerUpdate);
    if (mounted) setState(() {});
    // If it's ready but not yet playing, start it only if route is active.
    final bool isTopRoute = ModalRoute.of(context)?.isCurrent ?? true;
    if (_isInitialized &&
        widget.autoPlay &&
        _isRouteActive &&
        isTopRoute &&
        !_autoPlaySuppressed &&
        !controller.value.isPlaying) {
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

      // Before creating our own controller, evict any cached preview controller
      // for the same URL from VideoCacheManager. On Android, having two
      // VideoPlayerController instances for the same URL causes the OS to
      // arbitrate exclusive audio focus between them, producing a
      // brief pause-then-resume stutter the moment the cached controller
      // is eventually released. Evicting it here ensures only one
      // hardware-decoder instance is ever active for this URL at a time.
      if (widget.videoUrl != null) {
        VideoCacheManager().evictUrl(widget.videoUrl!);
      }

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

      // Keep UI in sync when position/playing state changes
      _controller!.addListener(_onControllerUpdate);

      if (!mounted) return;

      // Mount the VideoPlayer texture surface first to prevent re-binding stutter
      setState(() => _isInitialized = true);

      // Start playback after the texture is mounted only if the screen is actively in the foreground
      final bool isTopRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (widget.autoPlay &&
          _isRouteActive &&
          isTopRoute &&
          !_autoPlaySuppressed) {
        _controller!.play();
      }
    } catch (_) {
      if (mounted) setState(() => _isError = true);
    }
  }

  void _onControllerUpdate() {
    // Only rebuild for discrete state changes (play/pause/error/end).
    // Position updates (60 fps) are handled inside _PlayerBody via
    // ValueListenableBuilder so we do NOT call setState here for every frame.
    if (!mounted) return;
    final v = _controller?.value;
    if (v == null) return;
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

  void _togglePlay() {
    if (_controller == null) return;
    try {
      _controller!.value.isPlaying ? pause() : play();
    } catch (_) {}
  }

  void _toggleFullScreen() async {
    if (_controller == null) return;
    if (widget.isFullscreen) {
      Navigator.pop(context, _controller!.value.position);
    } else {
      final wasPlaying = _controller!.value.isPlaying;

      _isTransitioningToFullscreen = true;
      try {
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
      } finally {
        _isTransitioningToFullscreen = false;
      }
    }
  }

  @override
  void didPushNext() {
    // Another route was pushed over this screen (e.g. Chat thread, Seller profile).
    if (_isTransitioningToFullscreen) return;
    _isRouteActive = false;
    _autoPlaySuppressed = true;
    _wasPlayingBeforeRoute = _controller?.value.isPlaying ?? false;
    pause();
  }

  @override
  void didPopNext() {
    // Returned to this screen from a pushed route.
    if (_isTransitioningToFullscreen) return;
    _isRouteActive = true;
    _autoPlaySuppressed = false;
    if (widget.autoResumeOnPop && _wasPlayingBeforeRoute) {
      play();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App backgrounded or paused (e.g. phone call, screen lock, home button).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _wasPlayingBeforeRoute = _controller?.value.isPlaying ?? false;
      pause();
    }
  }

  void pause() {
    _autoPlaySuppressed = true;
    try {
      if (_controller != null && _controller!.value.isPlaying) {
        _controller!.pause();
      }
    } catch (_) {}
  }

  void play() {
    _autoPlaySuppressed = false;
    try {
      if (_controller != null && !_controller!.value.isPlaying) {
        _controller!.play();
      }
    } catch (_) {}
  }

  /// Format Duration → "m:ss"
  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    AppVideoPlayer._activeInstances.remove(this);
    if (_subscribedRoute != null) {
      routeObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    WidgetsBinding.instance.removeObserver(this);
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
            ? _LoadingPlaceholder(
                height: h,
                coverImageUrl: widget.coverImageUrl,
              )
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
  final String? coverImageUrl;

  const _LoadingPlaceholder({required this.height, this.coverImageUrl});

  @override
  Widget build(BuildContext context) {
    if (coverImageUrl != null && coverImageUrl!.isNotEmpty) {
      final resolvedUrl = ApiUrl.resolveUrl(coverImageUrl!);
      return SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            resolvedUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: resolvedUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: AppColors.bgColor),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.blackColor.withValues(alpha: 0.1),
                    ),
                  )
                : Image.asset(resolvedUrl, fit: BoxFit.cover),
            Center(
              child: Container(
                padding: EdgeInsets.all(12.sp),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blackColor.withValues(alpha: 0.4),
                ),
                child: SizedBox(
                  width: 24.sp,
                  height: 24.sp,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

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
              context.l10n.couldNotLoadVideo,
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

          // ── Centre Play / Pause / Buffering icon ─────────────────────────
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (_, value, __) {
              if (value.isBuffering) {
                // Buffering — show a subtle spinner, NOT the play-pause icon.
                // Previously this showed the play button because isPlaying
                // briefly becomes false while the decoder refills its buffer,
                // giving the false impression that the video had paused.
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
                // Explicitly paused by the user — show the play button.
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

          // ── Controls bar ─────────────────────────────────────────────────
          Positioned(
            bottom: 10.sp,
            left: 10.sp,
            right: 10.sp,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap:
                  () {}, // Prevent taps in controls area from triggering video toggle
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
                  );
                },
              ),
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
