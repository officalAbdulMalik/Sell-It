import 'package:cell_it/core/constants/api_url.dart';
import 'package:video_player/video_player.dart';

class VideoCacheManager {
  static final VideoCacheManager _instance = VideoCacheManager._internal();
  factory VideoCacheManager() => _instance;
  VideoCacheManager._internal();

  // Keep at most 2 video controllers cached for previews to prevent OOM
  final int _maxCacheSize = 2;
  final Map<String, VideoPlayerController> _cache = {};
  final List<String> _usageOrder = [];
  final Map<String, int> _refCounts = {};

  Future<VideoPlayerController> getController(String url) async {
    final resolvedUrl = ApiUrl.resolveUrl(url);
    if (resolvedUrl.isEmpty) {
      throw ArgumentError('Empty video URL');
    }

    // If it's already in the cache, verify it is still valid
    final cached = _cache[resolvedUrl];
    if (cached != null) {
      try {
        if (cached.value.isInitialized) {
          _usageOrder.remove(resolvedUrl);
          _usageOrder.add(resolvedUrl);
          _refCounts[resolvedUrl] = (_refCounts[resolvedUrl] ?? 0) + 1;
          return cached;
        }
      } catch (_) {
        // Was disposed, remove from cache
        _cache.remove(resolvedUrl);
        _usageOrder.remove(resolvedUrl);
        _refCounts.remove(resolvedUrl);
      }
    }

    // Evict unused controllers before creating a new one
    _evictUnused();

    final uri = Uri.tryParse(resolvedUrl);
    if (uri == null) {
      throw ArgumentError('Invalid video URL: $resolvedUrl');
    }

    final controller = VideoPlayerController.networkUrl(
      uri,
      // mixWithOthers:true because preview cards are always muted.
      // This prevents the OS from granting exclusive audio focus to the
      // preview controller, which would compete with AppVideoPlayer when
      // the user navigates to a detail screen and causes the brief
      // pause-then-resume stutter on Android.
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await controller.initialize();
    } catch (e) {
      try {
        await controller.dispose();
      } catch (_) {}
      rethrow;
    }

    final doubleCheck = _cache[resolvedUrl];
    if (doubleCheck != null) {
      try {
        await controller.dispose();
      } catch (_) {}
      _usageOrder.remove(resolvedUrl);
      _usageOrder.add(resolvedUrl);
      _refCounts[resolvedUrl] = (_refCounts[resolvedUrl] ?? 0) + 1;
      return doubleCheck;
    }

    _cache[resolvedUrl] = controller;
    _usageOrder.add(resolvedUrl);
    _refCounts[resolvedUrl] = (_refCounts[resolvedUrl] ?? 0) + 1;

    return controller;
  }

  void _evictUnused() {
    if (_cache.length >= _maxCacheSize) {
      for (final candidateUrl in List<String>.from(_usageOrder)) {
        if ((_refCounts[candidateUrl] ?? 0) > 0) continue;

        final candidate = _cache.remove(candidateUrl);
        _usageOrder.remove(candidateUrl);
        _refCounts.remove(candidateUrl);
        try {
          candidate?.dispose();
        } catch (_) {}
        if (_cache.length < _maxCacheSize) break;
      }
    }
  }

  void release(String url) {
    final resolvedUrl = ApiUrl.resolveUrl(url);
    final count = _refCounts[resolvedUrl];
    if (count == null) return;
    if (count <= 1) {
      _refCounts.remove(resolvedUrl);
      _evictUnused();
    } else {
      _refCounts[resolvedUrl] = count - 1;
    }
  }

  void removeController(String url) {
    final resolvedUrl = ApiUrl.resolveUrl(url);
    final controller = _cache.remove(resolvedUrl);
    _usageOrder.remove(resolvedUrl);
    _refCounts.remove(resolvedUrl);
    try {
      controller?.dispose();
    } catch (_) {}
  }

  /// Immediately pauses and evicts the cached controller for [url] (if any).
  /// Call this before creating an owned controller for the same URL so that
  /// there is never more than one hardware-decoder instance per video at a time.
  void evictUrl(String url) {
    final resolvedUrl = ApiUrl.resolveUrl(url);
    final controller = _cache.remove(resolvedUrl);
    _usageOrder.remove(resolvedUrl);
    _refCounts.remove(resolvedUrl);
    if (controller != null) {
      try {
        controller.pause();
        controller.dispose();
      } catch (_) {}
    }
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
