import 'package:video_player/video_player.dart';

class VideoCacheManager {
  static final VideoCacheManager _instance = VideoCacheManager._internal();
  factory VideoCacheManager() => _instance;
  VideoCacheManager._internal();

  final int _maxCacheSize = 8;
  final Map<String, VideoPlayerController> _cache = {};
  // Track keys by usage time to implement LRU (Least Recently Used)
  final List<String> _usageOrder = [];

  Future<VideoPlayerController> getController(String url) async {
    // If it's already in the cache, mark it as recently used and return it
    if (_cache.containsKey(url)) {
      _usageOrder.remove(url);
      _usageOrder.add(url);
      return _cache[url]!;
    }

    // If cache is full, dispose the oldest controller
    if (_cache.length >= _maxCacheSize) {
      final oldestUrl = _usageOrder.removeAt(0);
      final oldestController = _cache.remove(oldestUrl);
      await oldestController?.dispose();
    }

    // Create and initialize new controller
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize();
    } catch (e) {
      // If initialization fails, dispose and throw
      await controller.dispose();
      rethrow;
    }
    
    // Check again in case multiple requests for the same URL were fired concurrently
    if (_cache.containsKey(url)) {
      await controller.dispose(); // discard the duplicate
      _usageOrder.remove(url);
      _usageOrder.add(url);
      return _cache[url]!;
    }

    _cache[url] = controller;
    _usageOrder.add(url);

    return controller;
  }
  
  void removeController(String url) {
     final controller = _cache.remove(url);
     _usageOrder.remove(url);
     controller?.dispose();
  }

  void clearCache() {
    for (final controller in _cache.values) {
      controller.dispose();
    }
    _cache.clear();
    _usageOrder.clear();
  }
}
