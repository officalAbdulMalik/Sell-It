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

  @override
  State<AutoPlayVideoPreview> createState() => _AutoPlayVideoPreviewState();
}

class _AutoPlayVideoPreviewState extends State<AutoPlayVideoPreview> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    if (widget.videoUrl.isEmpty) return;

    if (info.visibleFraction > widget.visibleFractionThreshold) {
      if (_videoController == null) {
        _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
          ..initialize().then((_) {
            if (mounted) {
              setState(() {
                _isVideoInitialized = true;
              });
              _videoController?.setVolume(0);
              _videoController?.setLooping(true);
              _videoController?.play();
            }
          });
      } else if (_isVideoInitialized) {
        _videoController?.play();
      }
    } else {
      if (_videoController != null && _isVideoInitialized) {
        _videoController?.pause();
      }
      if (info.visibleFraction == 0 && _videoController != null) {
        _videoController?.dispose();
        _videoController = null;
        if (mounted) {
          setState(() {
            _isVideoInitialized = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    return VisibilityDetector(
      key: Key(widget.visibilityKey),
      onVisibilityChanged: _handleVisibilityChanged,
      child: _isVideoInitialized && _videoController != null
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
    );
  }
}
