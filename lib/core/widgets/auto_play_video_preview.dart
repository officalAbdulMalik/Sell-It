import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:cell_it/core/services/video_cache_manager.dart';

class AutoPlayVideoPreview extends StatefulWidget {
  final String videoUrl;
  final String visibilityKey;
  final double visibleFractionThreshold;
  final BoxFit fit;

  const AutoPlayVideoPreview({
    super.key,
    required this.videoUrl,
    required this.visibilityKey,
    this.visibleFractionThreshold = 0.6,
    this.fit = BoxFit.cover,
  });

  @override
  State<AutoPlayVideoPreview> createState() => _AutoPlayVideoPreviewState();
}

class _AutoPlayVideoPreviewState extends State<AutoPlayVideoPreview> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isVisible = false;
  bool _isHolding = false;
  bool _isInitializing = false;

  @override
  void dispose() {
    // DO NOT dispose the controller here; the VideoCacheManager owns it.
    _videoController?.pause();
    super.dispose();
  }

  void _checkPlayState() {
    if (widget.videoUrl.isEmpty) return;

    bool shouldPlay = _isVisible || _isHolding;

    if (shouldPlay) {
      if (_videoController == null && !_isInitializing) {
        _isInitializing = true;
        VideoCacheManager()
            .getController(widget.videoUrl)
            .then((controller) {
              if (!mounted) return;
              setState(() {
                _videoController = controller;
                _isVideoInitialized = true;
                _isInitializing = false;
              });
              _videoController?.setLooping(true);
              // Double check if we still should play after initialization
              if (_isVisible || _isHolding) {
                _videoController?.setVolume(0.0).then((_) {
                  _videoController?.play();
                });
              }
            })
            .catchError((_) {
              if (mounted) {
                setState(() {
                  _isInitializing = false;
                });
              }
            });
      } else if (_isVideoInitialized) {
        _videoController?.setVolume(0.0).then((_) {
          _videoController?.play();
        });
      }
    } else {
      if (_videoController != null && _isVideoInitialized) {
        _videoController?.pause();
      }
    }
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    if (widget.videoUrl.isEmpty) return;

    bool wasVisible = _isVisible;
    _isVisible = info.visibleFraction > widget.visibleFractionThreshold;

    if (wasVisible != _isVisible) {
      if (mounted) setState(() {});
      _checkPlayState();
    }

    // Do NOT dispose the controller here to keep it cached.
    // _checkPlayState() already pauses it if shouldPlay is false.
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    bool shouldPlay = _isVisible || _isHolding;

    return VisibilityDetector(
      key: Key(widget.visibilityKey),
      onVisibilityChanged: _handleVisibilityChanged,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) {
          if (mounted) {
            setState(() {
              _isHolding = true;
            });
            _checkPlayState();
          }
        },
        onPointerUp: (_) {
          if (mounted) {
            setState(() {
              _isHolding = false;
            });
            _checkPlayState();
          }
        },
        onPointerCancel: (_) {
          if (mounted) {
            setState(() {
              _isHolding = false;
            });
            _checkPlayState();
          }
        },
        child: AnimatedOpacity(
          opacity: shouldPlay && _isVideoInitialized && _videoController != null
              ? 1.0
              : 0.0,
          duration: const Duration(milliseconds: 300),
          child: (_isVideoInitialized &&
                  _videoController != null &&
                  _videoController!.value.isInitialized &&
                  _videoController!.value.size.width > 0 &&
                  _videoController!.value.size.height > 0)
              ? SizedBox.expand(
                  child: FittedBox(
                    fit: widget.fit,
                    child: SizedBox(
                      width: _videoController!.value.size.width,
                      height: _videoController!.value.size.height,
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                )
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}
