import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/routes/route_observer.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/data/repositories/home_feed_repository.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

// ── Lightweight Playback Metrics Collector ───────────────────────────────────

class VideoPlaybackMetrics {
  final String adId;
  final int index;
  final Stopwatch _watchStopwatch = Stopwatch();
  DateTime? _initStartTime;
  int? ttffMs;
  int bufferCount = 0;
  int totalBufferDurationMs = 0;
  DateTime? _bufferStartTime;
  int loopCompletions = 0;
  bool isStarted = false;

  VideoPlaybackMetrics({required this.adId, required this.index});

  void onInitStarted() {
    _initStartTime = DateTime.now();
  }

  void onFirstFrameRendered() {
    if (ttffMs == null && _initStartTime != null) {
      ttffMs = DateTime.now().difference(_initStartTime!).inMilliseconds;
      isStarted = true;
      _watchStopwatch.start();
      debugPrint(
        '📊 [VideoMetrics] Video #$index (Ad: $adId) -> TTFF: ${ttffMs}ms | Started',
      );
    }
  }

  void onBufferStateChanged(bool isBuffering) {
    if (isBuffering) {
      bufferCount++;
      _bufferStartTime = DateTime.now();
    } else if (_bufferStartTime != null) {
      final duration = DateTime.now()
          .difference(_bufferStartTime!)
          .inMilliseconds;
      totalBufferDurationMs += duration;
      _bufferStartTime = null;
    }
  }

  void onLoopCompleted() {
    loopCompletions++;
    debugPrint(
      '🔁 [VideoMetrics] Video #$index (Ad: $adId) -> Loop completed ($loopCompletions times)',
    );
  }

  void onSwipeAway() {
    _watchStopwatch.stop();
    final watchTimeSec = (_watchStopwatch.elapsedMilliseconds / 1000)
        .toStringAsFixed(1);
    final isEarlySwipe = _watchStopwatch.elapsedMilliseconds < 3000;

    debugPrint(
      '🏁 [VideoMetrics] Video #$index (Ad: $adId) summary: '
      'Watch: ${watchTimeSec}s | TTFF: ${ttffMs ?? -1}ms | '
      'Buffers: $bufferCount (${totalBufferDurationMs}ms) | '
      'Loops: $loopCompletions | EarlySwipe: $isEarlySwipe',
    );
  }
}

// ── Network-Aware Preload Controller ─────────────────────────────────────────

class NetworkPreloadManager {
  static final NetworkPreloadManager instance = NetworkPreloadManager._();
  NetworkPreloadManager._();

  final List<int> _recentTtffRecords = [];

  void recordTtff(int ttffMs) {
    _recentTtffRecords.add(ttffMs);
    if (_recentTtffRecords.length > 5) {
      _recentTtffRecords.removeAt(0);
    }
  }

  /// Returns true if recent network response time suggests fast connection
  bool get isFastNetwork {
    if (_recentTtffRecords.isEmpty) return true; // Default optimistic
    final avg =
        _recentTtffRecords.reduce((a, b) => a + b) / _recentTtffRecords.length;
    return avg < 1200; // < 1.2s TTFF considered good network
  }
}

// ── Main Video Feed Screen ───────────────────────────────────────────────────

class VideoFeedScreen extends StatefulWidget {
  final List<FeedItemModel>? initialItems;

  const VideoFeedScreen({super.key, this.initialItems});

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen>
    with WidgetsBindingObserver, RouteAware {
  late final PageController _pageController;
  final HomeFeedRepository _repository = HomeFeedRepository();

  // In-memory feed cache: persists across screen navigations so returning is instant (0ms loading)
  static List<FeedItemModel>? _cachedVideoFeedItems;

  List<FeedItemModel> _videoItems = [];
  bool _isLoading = true;
  bool _isFetchingMore = false;
  String? _errorMessage;

  int _currentIndex = 0;
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, Future<VideoPlayerController?>> _controllerFutures = {};
  final Map<int, bool> _isPlayingMap = {};
  final Map<int, VideoPlaybackMetrics> _metricsMap = {};

  bool _isExiting = false;
  bool _isRouteActive = true;
  ModalRoute<dynamic>? _subscribedRoute;

  void _handleBackNavigation() {
    if (_isExiting) return;
    _isExiting = true;
    _pauseAndMuteAllControllers();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _pauseAndMuteAllControllers() {
    for (final controller in _controllers.values) {
      try {
        controller.pause();
        controller.setVolume(0.0);
      } catch (_) {}
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();

    if (widget.initialItems != null && widget.initialItems!.isNotEmpty) {
      _filterAndSetVideos(widget.initialItems!);
    } else if (_cachedVideoFeedItems != null &&
        _cachedVideoFeedItems!.isNotEmpty) {
      // Instant cache hit: Render immediately without showing a loading spinner
      _videoItems = List.from(_cachedVideoFeedItems!);
      _isLoading = false;
      _precachePosters(0, 4);
      _syncControllersForIndex(0);
      // Silently refresh in the background
      _silentRefreshFeed();
    } else {
      // First time entry in this session: fetch API and show initial loading
      _fetchVideoFeed();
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
    // Pre-cache posters for the first batch of videos
    if (_videoItems.isNotEmpty) {
      _precachePosters(0, 4);
    }
  }

  @override
  void didPushNext() {
    _isRouteActive = false;
    _pauseAndMuteAllControllers();
  }

  @override
  void didPopNext() {
    _isRouteActive = true;
    if (!_isExiting && (_isPlayingMap[_currentIndex] ?? true)) {
      _controllers[_currentIndex]?.setVolume(1.0);
      _controllers[_currentIndex]?.play();
      _isPlayingMap[_currentIndex] = true;
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pauseAndMuteAllControllers();
    } else if (state == AppLifecycleState.resumed &&
        !_isExiting &&
        _isRouteActive) {
      if (_isPlayingMap[_currentIndex] ?? true) {
        _controllers[_currentIndex]?.setVolume(1.0);
        _controllers[_currentIndex]?.play();
      }
    }
  }

  @override
  void dispose() {
    _isExiting = true;
    if (_subscribedRoute != null) {
      routeObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _disposeAllControllers();
    super.dispose();
  }

  void _disposeAllControllers() {
    _metricsMap[_currentIndex]?.onSwipeAway();
    for (final controller in _controllers.values) {
      try {
        controller.pause();
        controller.setVolume(0.0);
        controller.dispose();
      } catch (_) {}
    }
    _controllers.clear();
    _controllerFutures.clear();
    _isPlayingMap.clear();
    _metricsMap.clear();
  }

  Future<void> _fetchVideoFeed() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _repository.getFeed();
      final allAds = [...response.popularProducts, ...response.recentlyViewed];
      _filterAndSetVideos(allAds);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Could not load video feed';
        });
      }
    }
  }

  /// Silently refreshes the feed cache in the background without disturbing the user's UI
  Future<void> _silentRefreshFeed() async {
    try {
      final response = await _repository.getFeed();
      final allAds = [...response.popularProducts, ...response.recentlyViewed];
      final filtered = _filterVideoItems(allAds);

      if (filtered.isNotEmpty) {
        final List<FeedItemModel> feedVideos = [];
        const initialBatch = 25;
        for (int i = 0; i < initialBatch; i++) {
          feedVideos.add(filtered[i % filtered.length]);
        }
        _cachedVideoFeedItems = feedVideos;
      }
    } catch (e) {
      debugPrint('VideoFeedScreen: Silent background feed refresh error: $e');
    }
  }

  /// Pagination: Fetch next feed batch before user reaches the end
  Future<void> _fetchMoreVideos() async {
    if (_isFetchingMore) return;
    _isFetchingMore = true;

    try {
      final response = await _repository.getFeed();
      final newAds = [...response.popularProducts, ...response.recentlyViewed];
      final filteredNew = _filterVideoItems(newAds);

      if (filteredNew.isNotEmpty && mounted) {
        setState(() {
          _videoItems.addAll(filteredNew);
          _cachedVideoFeedItems = _videoItems;
        });
        _precachePosters(
          _videoItems.length - filteredNew.length,
          filteredNew.length,
        );
      }
    } catch (e) {
      debugPrint('VideoFeedScreen: Error fetching more video feed items: $e');
    } finally {
      _isFetchingMore = false;
    }
  }

  List<FeedItemModel> _filterVideoItems(List<FeedItemModel> items) {
    final seenIds = <String>{};
    return items.where((item) {
      final hasVideo =
          item.videoUrl != null && item.videoUrl!.trim().isNotEmpty;
      if (!hasVideo) return false;
      if (seenIds.contains(item.id)) return false;
      seenIds.add(item.id);
      return true;
    }).toList();
  }

  void _filterAndSetVideos(List<FeedItemModel> items) {
    final filtered = _filterVideoItems(items);

    // Initial batch of looped videos to ensure continuous vertical feed
    final List<FeedItemModel> feedVideos = [];
    if (filtered.isNotEmpty) {
      const initialBatch = 25;
      for (int i = 0; i < initialBatch; i++) {
        feedVideos.add(filtered[i % filtered.length]);
      }
    }

    _cachedVideoFeedItems = feedVideos;

    setState(() {
      _videoItems = feedVideos;
      _isLoading = false;
    });

    if (_videoItems.isNotEmpty) {
      _precachePosters(0, 4);
      _syncControllersForIndex(0);
    }
  }

  /// Pre-caches poster thumbnails in RAM/disk image cache for instant rendering
  void _precachePosters(int startIndex, int count) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (
        int i = startIndex;
        i < startIndex + count && i < _videoItems.length;
        i++
      ) {
        final imgUrl = _videoItems[i].firstImage;
        if (imgUrl.isNotEmpty) {
          final resolved = ApiUrl.resolveUrl(imgUrl);
          precacheImage(
            CachedNetworkImageProvider(resolved),
            context,
          ).catchError((_) {});
        }
      }
    });
  }

  /// CDN-ready URL resolution
  String _resolveFullVideoUrl(String rawUrl) {
    return ApiUrl.resolveUrl(rawUrl);
  }

  VideoPlaybackMetrics _getOrCreateMetrics(int index) {
    return _metricsMap.putIfAbsent(
      index,
      () => VideoPlaybackMetrics(adId: _videoItems[index].id, index: index),
    );
  }

  /// Initializes controller from disk cache or network stream with smart bandwidth handling
  Future<VideoPlayerController?> _getInitializedController(int index) {
    if (index < 0 || index >= _videoItems.length) return Future.value(null);

    // If controller is already available and initialized, return immediately
    if (_controllers.containsKey(index)) {
      return Future.value(_controllers[index]);
    }

    // If already in-flight, return the existing future to prevent duplicate initializations
    if (_controllerFutures.containsKey(index)) {
      return _controllerFutures[index]!;
    }

    final rawUrl = _videoItems[index].videoUrl;
    if (rawUrl == null || rawUrl.isEmpty) return Future.value(null);

    final future = _initializeControllerInternal(index, rawUrl);
    _controllerFutures[index] = future;
    return future;
  }

  Future<VideoPlayerController?> _initializeControllerInternal(
    int index,
    String rawUrl,
  ) async {
    final fullUrl = _resolveFullVideoUrl(rawUrl);
    final metrics = _getOrCreateMetrics(index);
    metrics.onInitStarted();

    try {
      final fileInfo = await DefaultCacheManager().getFileFromCache(fullUrl);
      VideoPlayerController controller;

      if (fileInfo != null && await fileInfo.file.exists()) {
        // Cache Hit: Instant zero-network offline file playback
        controller = VideoPlayerController.file(fileInfo.file);
      } else {
        // Cache Miss: Stream immediately from CDN
        controller = VideoPlayerController.networkUrl(
          Uri.parse(fullUrl),
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
        );

        // Background caching for subsequent views and seamless loops
        DefaultCacheManager()
            .downloadFile(fullUrl)
            .then((_) {}, onError: (_) {});
      }

      await controller.initialize();
      controller.setLooping(true);

      // Attach listener for playback metrics (TTFF, Buffering, Completion)
      controller.addListener(() {
        final val = controller.value;
        if (val.isInitialized && val.position > Duration.zero) {
          metrics.onFirstFrameRendered();
          if (metrics.ttffMs != null) {
            NetworkPreloadManager.instance.recordTtff(metrics.ttffMs!);
          }
        }
        metrics.onBufferStateChanged(val.isBuffering);

        // Loop detection
        if (val.duration.inMilliseconds > 0 &&
            val.position.inMilliseconds >= val.duration.inMilliseconds - 100) {
          metrics.onLoopCompleted();
        }
      });

      if (!mounted) {
        try {
          await controller.pause();
          await controller.setVolume(0.0);
          await controller.dispose();
        } catch (_) {}
        return null;
      }

      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (_isExiting || !_isRouteActive || !isCurrentRoute) {
        try {
          await controller.pause();
          await controller.setVolume(0.0);
          await controller.dispose();
        } catch (_) {}
        return null;
      }

      // Non-active controllers MUST remain paused at frame 0
      if (index != _currentIndex) {
        await controller.pause();
      }

      _controllers[index] = controller;
      _controllerFutures.remove(index);

      // If this controller just finished initializing and is the active index, play it
      if (index == _currentIndex &&
          mounted &&
          !_isExiting &&
          _isRouteActive &&
          isCurrentRoute) {
        controller.play();
        _isPlayingMap[index] = true;
        setState(() {});
      }

      return controller;
    } catch (e) {
      debugPrint('VideoFeedScreen: Error loading video at index $index: $e');
      _controllerFutures.remove(index);
      return null;
    }
  }

  /// TikTok/Reels Style Sliding Window Manager:
  /// Keeps: [N-1 (warm/paused), N (playing), N+1 (pre-warmed), N+2 (pre-warmed)]
  /// Immediately disposes any controllers outside this active window.
  void _syncControllersForIndex(int activeIndex) {
    if (_isExiting || !_isRouteActive) return;

    // 1. Immediately play active controller if ready, or initialize it
    if (_controllers.containsKey(activeIndex)) {
      _controllers[activeIndex]!.setVolume(1.0);
      _controllers[activeIndex]!.play();
      _isPlayingMap[activeIndex] = true;
    } else {
      _getInitializedController(activeIndex);
    }

    // 2. High Priority Pre-warming: N+1 (Immediate next video)
    if (activeIndex + 1 < _videoItems.length) {
      _getInitializedController(activeIndex + 1);
    }

    // 3. Medium Priority Pre-warming: N+2 (Two videos ahead)
    if (activeIndex + 2 < _videoItems.length) {
      _getInitializedController(activeIndex + 2);
    }

    // 4. Low Priority Pre-warming: N-1 (Previous video for instant back-swipe)
    if (activeIndex - 1 >= 0) {
      _getInitializedController(activeIndex - 1);
    }

    // 5. Sliding Window Cleanup: Evict controllers outside [N-1, N+2]
    final keysToRemove = <int>[];
    _controllers.forEach((idx, ctrl) {
      if (idx < activeIndex - 1 || idx > activeIndex + 2) {
        try {
          ctrl.pause();
          ctrl.setVolume(0.0);
          ctrl.dispose();
        } catch (_) {}
        keysToRemove.add(idx);
      }
    });

    for (final key in keysToRemove) {
      _controllers.remove(key);
      _controllerFutures.remove(key);
      _isPlayingMap.remove(key);
      _metricsMap.remove(key);
    }
  }

  void _onPageChanged(int newIndex) {
    // 1. Finalize metrics & pause previous video
    _metricsMap[_currentIndex]?.onSwipeAway();
    _controllers[_currentIndex]?.pause();
    _isPlayingMap[_currentIndex] = false;

    _currentIndex = newIndex;

    // 2. Synchronize active and pre-warmed controllers
    _syncControllersForIndex(_currentIndex);

    // 3. Pre-cache posters ahead of time
    _precachePosters(_currentIndex + 1, 4);

    // 4. Pagination check: Fetch next batch when 10–12 items remain
    if (_videoItems.length - _currentIndex <= 12) {
      _fetchMoreVideos();
    }

    setState(() {});
  }

  void _togglePlayPause(int index) {
    final controller = _controllers[index];
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      controller.pause();
      _isPlayingMap[index] = false;
    } else {
      controller.play();
      _isPlayingMap[index] = true;
    }
    setState(() {});
  }

  void _handleShare(FeedItemModel item) {
    final title = item.displayTitle;
    final price = item.displayPrice;
    final deepLink = 'https://cell-it-app.web.app/ad/${item.id}';
    final imageUrl = item.firstImage.isNotEmpty
        ? ApiUrl.resolveUrl(item.firstImage)
        : '';
    ShareHelper.shareAd(
      context: context,
      imageUrl: imageUrl,
      text: 'Check out this item on Cell-It: $title for $price\n$deepLink',
    );
  }

  void _navigateToDetail(FeedItemModel item) {
    _controllers[_currentIndex]?.pause();
    _isPlayingMap[_currentIndex] = false;
    setState(() {});
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FeedAdDetailScreen(id: item.id, previewItem: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // ── Main Video PageView Body ─────────────────────────────────────
            _VideoFeedBody(
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              videoItems: _videoItems,
              pageController: _pageController,
              controllers: _controllers,
              isPlayingMap: _isPlayingMap,
              onPageChanged: _onPageChanged,
              onTogglePlayPause: _togglePlayPause,
              onNavigateToDetail: _navigateToDetail,
              onShare: _handleShare,
              onRetry: _fetchVideoFeed,
            ),

            // ── Top Bar (Back Button + Title) ────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _VideoFeedTopBar(onBack: _handleBackNavigation),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Separated Feed Body StatelessWidget ──────────────────────────────────────

class _VideoFeedBody extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final List<FeedItemModel> videoItems;
  final PageController pageController;
  final Map<int, VideoPlayerController> controllers;
  final Map<int, bool> isPlayingMap;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onTogglePlayPause;
  final ValueChanged<FeedItemModel> onNavigateToDetail;
  final ValueChanged<FeedItemModel> onShare;
  final VoidCallback onRetry;

  const _VideoFeedBody({
    required this.isLoading,
    required this.errorMessage,
    required this.videoItems,
    required this.pageController,
    required this.controllers,
    required this.isPlayingMap,
    required this.onPageChanged,
    required this.onTogglePlayPause,
    required this.onNavigateToDetail,
    required this.onShare,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.stepperTextColor),
      );
    }

    if (errorMessage != null) {
      return _VideoFeedErrorView(errorMessage: errorMessage!, onRetry: onRetry);
    }

    if (videoItems.isEmpty) {
      return const _VideoFeedEmptyView();
    }

    return PageView.builder(
      controller: pageController,
      scrollDirection: Axis.vertical,
      itemCount: videoItems.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        final item = videoItems[index];
        final controller = controllers[index];
        final isPlaying = isPlayingMap[index] ?? false;

        return _VideoFeedPageItem(
          item: item,
          controller: controller,
          isPlaying: isPlaying,
          onTogglePlayPause: () => onTogglePlayPause(index),
          onViewAd: () => onNavigateToDetail(item),
          onShare: () => onShare(item),
        );
      },
    );
  }
}

// ── Single Page Stack Layer ──────────────────────────────────────────────────

class _VideoFeedPageItem extends StatelessWidget {
  final FeedItemModel item;
  final VideoPlayerController? controller;
  final bool isPlaying;
  final VoidCallback onTogglePlayPause;
  final VoidCallback onViewAd;
  final VoidCallback onShare;

  const _VideoFeedPageItem({
    required this.item,
    required this.controller,
    required this.isPlaying,
    required this.onTogglePlayPause,
    required this.onViewAd,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Video Surface with Smooth Poster Crossfade & Zero Initial Spinner
        _VideoPlayerSurface(
          item: item,
          controller: controller,
          isPlaying: isPlaying,
          onTap: onTogglePlayPause,
        ),

        // 2. Readability Gradient Vignette
        const Positioned.fill(child: _VideoFeedGradientOverlay()),

        // 3. Bottom Ad Details Overlay (Isolated from video ticks)
        Positioned(
          left: 16.w,
          right: 80.w,
          bottom: 30.h,
          child: _VideoFeedOverlayDetails(item: item),
        ),

        // 4. Right Action Sidebar (Isolated from video ticks)
        Positioned(
          right: 16.w,
          bottom: 30.h,
          child: _VideoFeedSidebar(onViewAd: onViewAd, onShare: onShare),
        ),
      ],
    );
  }
}

// ── Optimized Video Player Surface with Zero-Spinner Poster Masking ──────────

class _VideoPlayerSurface extends StatelessWidget {
  final FeedItemModel item;
  final VideoPlayerController? controller;
  final bool isPlaying;
  final VoidCallback onTap;

  const _VideoPlayerSurface({
    required this.item,
    required this.controller,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = item.firstImage.isNotEmpty
        ? ApiUrl.resolveUrl(item.firstImage)
        : '';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Instant Poster Thumbnail (Zero spinner on initial swipe)
            if (thumbnailUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: thumbnailUrl,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 150),
                fadeOutDuration: const Duration(milliseconds: 150),
                placeholder: (_, __) => Container(color: Colors.black),
                errorWidget: (_, __, ___) => Container(
                  color: const Color(0xFF1A1A1A),
                  child: const Center(
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: Colors.white24,
                      size: 40,
                    ),
                  ),
                ),
              )
            else
              Container(color: Colors.black),

            // Layer 2: Video Player with smooth crossfade once decoded
            if (controller != null)
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: controller!,
                builder: (context, value, _) {
                  // Ready when initialized and has decoded the first frame
                  final isReady =
                      value.isInitialized &&
                      (value.isPlaying || value.position > Duration.zero);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Smooth transition from poster to video texture
                      AnimatedOpacity(
                        opacity: isReady ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: Center(
                          child: value.isInitialized
                              ? AspectRatio(
                                  aspectRatio: value.aspectRatio,
                                  child: VideoPlayer(controller!),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),

                      // Mid-playback Stalling Spinner: ONLY shown if video WAS playing and stalled
                      if (isReady && value.isBuffering && isPlaying)
                        const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white70,
                            strokeWidth: 2.5,
                          ),
                        ),

                      // Floating Play/Pause Tap Indicator
                      if (value.isInitialized && !value.isPlaying)
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 48.sp,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ── Top Navigation Bar ───────────────────────────────────────────────────────

class _VideoFeedTopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _VideoFeedTopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            IconButton(
              icon: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              onPressed: onBack,
            ),
            SizedBox(width: 8.w),
            Text(
              'Video Feed',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Background Gradient Overlay ──────────────────────────────────────────────

class _VideoFeedGradientOverlay extends StatelessWidget {
  const _VideoFeedGradientOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.35),
              Colors.transparent,
              Colors.transparent,
              Colors.black.withValues(alpha: 0.85),
            ],
            stops: const [0.0, 0.2, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}

// ── Product Details Overlay ──────────────────────────────────────────────────

class _VideoFeedOverlayDetails extends StatelessWidget {
  final FeedItemModel item;

  const _VideoFeedOverlayDetails({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.category.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              item.category,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        SizedBox(height: 8.h),
        Text(
          item.displayTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          item.displayPrice,
          style: TextStyle(
            color: const Color(0xFF4ADE80),
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.h),
        if (item.location.isNotEmpty)
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: Colors.white70,
                size: 14.sp,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  item.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

// ── Right Action Sidebar ─────────────────────────────────────────────────────

class _VideoFeedSidebar extends StatelessWidget {
  final VoidCallback onViewAd;
  final VoidCallback onShare;

  const _VideoFeedSidebar({required this.onViewAd, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VideoFeedActionButton(
          icon: Icons.open_in_new_rounded,
          label: 'View Ad',
          onTap: onViewAd,
        ),
        SizedBox(height: 20.h),
        _VideoFeedActionButton(
          icon: Icons.share_outlined,
          label: 'Share',
          onTap: onShare,
        ),
      ],
    );
  }
}

// ── Action Button ────────────────────────────────────────────────────────────

class _VideoFeedActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _VideoFeedActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: Icon(icon, color: Colors.white, size: 24.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ──────────────────────────────────────────────────────────────

class _VideoFeedEmptyView extends StatelessWidget {
  const _VideoFeedEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              color: Colors.white54,
              size: 64.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              'No Video Ads Found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'There are currently no ads with video demonstrations available.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error State ──────────────────────────────────────────────────────────────

class _VideoFeedErrorView extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const _VideoFeedErrorView({
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.white70, size: 48.sp),
          SizedBox(height: 12.h),
          Text(
            errorMessage,
            style: TextStyle(color: Colors.white70, fontSize: 16.sp),
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stepperTextColor,
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
