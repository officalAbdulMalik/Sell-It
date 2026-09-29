import 'package:cell_it/configs/routes/route_observer.dart';
import 'package:cell_it/core/services/video_cache_manager.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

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

  static final Set<_AutoPlayVideoPreviewState> _activeInstances = {};

  static void pauseAll() {
    for (final state in _activeInstances) {
      state._pause();
    }
  }

  @override
  State<AutoPlayVideoPreview> createState() => _AutoPlayVideoPreviewState();
}

class _AutoPlayVideoPreviewState extends State<AutoPlayVideoPreview>
    with RouteAware, WidgetsBindingObserver {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isVisible = false;
  bool _isHolding = false;
  bool _isInitializing = false;
  bool _isRouteActive = true;
  ModalRoute<dynamic>? _subscribedRoute;

  bool get _isControllerValid {
    if (_videoController == null) return false;
    try {
      return _videoController!.value.isInitialized;
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    AutoPlayVideoPreview._activeInstances.add(this);
    WidgetsBinding.instance.addObserver(this);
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
    _pause();
  }

  @override
  void didPopNext() {
    _isRouteActive = true;
    _checkPlayState();
  }

  @override
  void didPop() {
    _isRouteActive = false;
    _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _pause();
    } else if (state == AppLifecycleState.resumed && _isRouteActive) {
      _checkPlayState();
    }
  }

  void _pause() {
    try {
      _videoController?.pause();
    } catch (_) {}
  }

  @override
  void dispose() {
    AutoPlayVideoPreview._activeInstances.remove(this);
    if (_subscribedRoute != null) {
      routeObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _releaseController();
    super.dispose();
  }

  void _releaseController() {
    if (_videoController != null) {
      try {
        _videoController?.pause();
      } catch (_) {}
      VideoCacheManager().release(widget.videoUrl);
      _videoController = null;
      _isVideoInitialized = false;
      _isInitializing = false;
    }
  }

  void _checkPlayState() {
    if (widget.videoUrl.isEmpty || !mounted || !_isRouteActive) return;

    bool shouldPlay = (_isVisible || _isHolding) && _isRouteActive;

    if (shouldPlay) {
      if ((_videoController == null || !_isControllerValid) &&
          !_isInitializing) {
        _isInitializing = true;
        VideoCacheManager()
            .getController(widget.videoUrl)
            .then((controller) {
              if (!mounted) {
                VideoCacheManager().release(widget.videoUrl);
                return;
              }
              if (!_isVisible && !_isHolding) {
                // Scrolled away before initialization completed
                VideoCacheManager().release(widget.videoUrl);
                if (mounted) {
                  setState(() {
                    _isInitializing = false;
                  });
                }
                return;
              }
              setState(() {
                _videoController = controller;
                _isVideoInitialized = true;
                _isInitializing = false;
              });
              try {
                _videoController?.setLooping(true);
                if ((_isVisible || _isHolding) && _isRouteActive) {
                  _videoController?.setVolume(0.0).then((_) {
                    if (mounted &&
                        _isRouteActive &&
                        _isControllerValid &&
                        (_isVisible || _isHolding)) {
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
            if (mounted &&
                _isRouteActive &&
                _isControllerValid &&
                (_isVisible || _isHolding)) {
              _videoController?.play();
            }
          }).catchError((_) {});
        } catch (_) {}
      }
    } else {
      // Release decoder immediately when scrolled off-screen to avoid OOM
      if (_videoController != null) {
        _releaseController();
        if (mounted) setState(() {});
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

