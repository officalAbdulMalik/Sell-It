import 'package:video_player/video_player.dart';

class VideoCacheManager {
  static final VideoCacheManager _instance = VideoCacheManager._internal();
  factory VideoCacheManager() => _instance;
  VideoCacheManager._internal();

  final int _maxCacheSize = 16;
  final Map<String, VideoPlayerController> _cache = {};
  // Track keys by usage time to implement LRU (Least Recently Used)
  final List<String> _usageOrder = [];

  Future<VideoPlayerController> getController(String url) async {
    // If it's already in the cache, verify it is still valid
    final cached = _cache[url];
    if (cached != null) {
      try {
        if (cached.value.isInitialized) {
          _usageOrder.remove(url);
          _usageOrder.add(url);
          return cached;
        }
      } catch (_) {
        // Was disposed, remove from cache
        _cache.remove(url);
        _usageOrder.remove(url);
      }
    }

    // If cache is full, dispose the oldest controller
    if (_cache.length >= _maxCacheSize && _usageOrder.isNotEmpty) {
      final oldestUrl = _usageOrder.removeAt(0);
      final oldestController = _cache.remove(oldestUrl);
      try {
        await oldestController?.dispose();
      } catch (_) {}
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
      return doubleCheck;
    }

    _cache[url] = controller;
    _usageOrder.add(url);

    return controller;
  }

  void removeController(String url) {
    final controller = _cache.remove(url);
    _usageOrder.remove(url);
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
  }
}
