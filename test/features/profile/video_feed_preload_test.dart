import 'dart:async';

import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/profile/presentation/screens/video_feed_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Fake video plugin: records which URLs were opened, and lets the test
/// decide when each one finishes initializing.
class _FakeVideoPlatform extends VideoPlayerPlatform {
  final created = <String>[];
  final _events = <int, StreamController<VideoEvent>>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    created.add(options.dataSource.uri ?? '');
    final id = created.length;
    _events[id] = StreamController<VideoEvent>();
    return id;
  }

  @override
  Future<int?> create(DataSource dataSource) async =>
      createWithOptions(VideoCreationOptions(
        dataSource: dataSource,
        viewType: VideoViewType.textureView,
      ));

  /// Completes initialization of the [n]th created player (1-based).
  void finishLoading(int n) => _events[n]!.add(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 10),
        size: const Size(1080, 1920),
      ));

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
}

FeedItemModel _video(int i) => FeedItemModel.fromJson({
      '_id': 'ad$i',
      'videoUrl': 'https://cdn.example.com/v$i.mp4',
    });

void main() {
  late _FakeVideoPlatform platform;

  setUp(() {
    platform = _FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
  });

  testWidgets('loads the on-screen video alone, then the next one(s)',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: VideoFeedScreen(
            initialItems: [for (var i = 0; i < 5; i++) _video(i)],
          ),
        ),
      ),
    );
    await tester.pump();

    // Only video #0 is opened while the user waits for it.
    expect(platform.created, ['https://cdn.example.com/v0.mp4']);

    // Once it is ready, the next video(s) start preloading (1, or 2 on a
    // fast connection — the default before any timing has been measured).
    platform.finishLoading(1);
    await tester.pump();
    await tester.pump();
    expect(platform.created, [
      'https://cdn.example.com/v0.mp4',
      'https://cdn.example.com/v1.mp4',
      'https://cdn.example.com/v2.mp4',
    ]);

    // Never more than the window: nothing beyond N+2, no N-1 at index 0.
    expect(platform.created.length, 3);

    await tester.pumpWidget(const SizedBox());
  });
}
