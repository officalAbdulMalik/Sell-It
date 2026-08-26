import 'package:video_player/video_player.dart';

class VideoCacheManager {
  static final VideoCacheManager _instance = VideoCacheManager._internal();
  factory VideoCacheManager() => _instance;
  VideoCacheManager._internal();

  // Each cached entry is a live, fully-initialized video decoder holding
  // native buffers — not a lightweight handle. 16 of them alive at once
  // (easily reached just scrolling a feed of video ads, since every visible
  // AutoPlayVideoPreview shares this same cache) is enough to push a
  // memory-constrained device into an OOM crash after a few minutes of
  // browsing. A handful is plenty for the LRU's actual purpose — avoiding a
  // rebuffer on quick back/forward navigation.
  final int _maxCacheSize = 3;
  final Map<String, VideoPlayerController> _cache = {};
  // Track keys by usage time to implement LRU (Least Recently Used).
  final List<String> _usageOrder = [];

  // How many live widgets currently hold this controller. A widget still
  // mounted with a `VideoPlayer(controller)` in its tree (even paused, even
  // invisible behind an AnimatedOpacity) has an active listener on it — if
  // the cache disposes that controller anyway, the widget's own listener
  // callback touches it next and crashes with "used after being disposed".
  // Only entries with a zero refcount are eligible for eviction, regardless
  // of how long ago they were last fetched.
  final Map<String, int> _refCounts = {};

  /// Returns a ready controller for [url] and marks it as held by one more
  /// caller. Every successful call here must be matched by exactly one
  /// [release] call once that caller is done with it (typically in the
  /// widget's `dispose()`).
  Future<VideoPlayerController> getController(String url) async {
    // If it's already in the cache, verify it is still valid
    final cached = _cache[url];
    if (cached != null) {
      try {
        if (cached.value.isInitialized) {
          _usageOrder.remove(url);
          _usageOrder.add(url);
          _refCounts[url] = (_refCounts[url] ?? 0) + 1;
          return cached;
        }
      } catch (_) {
        // Was disposed, remove from cache
        _cache.remove(url);
        _usageOrder.remove(url);
        _refCounts.remove(url);
      }
    }

    // If cache is full, dispose the least-recently-used controller that
    // nothing currently holds. If every cached controller is still in use,
    // the cache is allowed to grow past _maxCacheSize this once rather than
    // dispose one a widget is still displaying.
    if (_cache.length >= _maxCacheSize) {
      for (final candidateUrl in List<String>.from(_usageOrder)) {
        if ((_refCounts[candidateUrl] ?? 0) > 0) continue;

        final candidate = _cache.remove(candidateUrl);
        _usageOrder.remove(candidateUrl);
        _refCounts.remove(candidateUrl);
        try {
          await candidate?.dispose();
        } catch (_) {}
        break;
      }
    }

    // Create and initialize new controller
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize();
    } catch (e) {
      // If initialization fails, dispose and throw
      try {
        await controller.dispose();
      } catch (_) {}
      rethrow;
    }

    // Check again in case multiple requests for the same URL were fired concurrently
    final doubleCheck = _cache[url];
    if (doubleCheck != null) {
      try {
        await controller.dispose(); // discard the duplicate
      } catch (_) {}
      _usageOrder.remove(url);
      _usageOrder.add(url);
      _refCounts[url] = (_refCounts[url] ?? 0) + 1;
      return doubleCheck;
    }

    _cache[url] = controller;
    _usageOrder.add(url);
    _refCounts[url] = (_refCounts[url] ?? 0) + 1;

    return controller;
  }

  /// Releases one hold on [url] acquired via [getController]. Once nothing
  /// holds it, it becomes eligible for LRU eviction (but isn't disposed
  /// immediately — it stays cached for quick reuse until space is needed).
  void release(String url) {
    final count = _refCounts[url];
    if (count == null) return;
    if (count <= 1) {
      _refCounts.remove(url);
    } else {
      _refCounts[url] = count - 1;
    }
  }

  void removeController(String url) {
    final controller = _cache.remove(url);
    _usageOrder.remove(url);
    _refCounts.remove(url);
    try {
      controller?.dispose();
    } catch (_) {}
  }

  void clearCache() {
    for (final controller in _cache.values) {
      try {
        controller.dispose();
      } catch (_) {}
    }
    _cache.clear();
    _usageOrder.clear();
    _refCounts.clear();
  }
}
