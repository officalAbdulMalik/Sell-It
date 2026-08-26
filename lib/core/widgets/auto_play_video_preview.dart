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

  bool get _isControllerValid {
    if (_videoController == null) return false;
    try {
      return _videoController!.value.isInitialized;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    try {
      if (_isControllerValid) {
        _videoController?.pause();
      }
    } catch (_) {}
    if (_videoController != null) {
      VideoCacheManager().release(widget.videoUrl);
    }
    super.dispose();
  }

  void _checkPlayState() {
    if (widget.videoUrl.isEmpty || !mounted) return;

    bool shouldPlay = _isVisible || _isHolding;

    if (shouldPlay) {
      if ((_videoController == null || !_isControllerValid) && !_isInitializing) {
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
              try {
                _videoController?.setLooping(true);
                if (_isVisible || _isHolding) {
                  _videoController?.setVolume(0.0).then((_) {
                    if (mounted && _isControllerValid) {
                      _videoController?.play();
                    }
                  }).catchError((_) {});
                }
              } catch (_) {}
            })
            .catchError((_) {
              if (mounted) {
                setState(() {
                  _isInitializing = false;
                });
              }
            });
      } else if (_isVideoInitialized && _isControllerValid) {
        try {
          _videoController?.setVolume(0.0).then((_) {
            if (mounted && _isControllerValid) {
              _videoController?.play();
            }
          }).catchError((_) {});
        } catch (_) {}
      }
    } else {
      if (_videoController != null && _isControllerValid) {
        try {
          _videoController?.pause();
        } catch (_) {}
      }
    }
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    if (widget.videoUrl.isEmpty || !mounted) return;

    bool wasVisible = _isVisible;
    _isVisible = info.visibleFraction > widget.visibleFractionThreshold;

    if (wasVisible != _isVisible) {
      if (mounted) setState(() {});
      _checkPlayState();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    bool shouldPlay = _isVisible || _isHolding;
    final bool valid = _isControllerValid;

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
          opacity: shouldPlay && valid ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: valid &&
                  _videoController!.value.size.width > 0 &&
                  _videoController!.value.size.height > 0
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
