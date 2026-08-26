/// Formatting helpers for media sizes, durations and bitrates.
class MediaFormat {
  MediaFormat._();

  /// `1.4 KB`, `16.2 MB`, `1.10 GB`.
  static String bytes(int value) {
    if (value <= 0) return '0 B';
    if (value < 1024) return '$value B';
    if (value < 1024 * 1024) {
      return '${(value / 1024).toStringAsFixed(1)} KB';
    }
    if (value < 1024 * 1024 * 1024) {
      return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(value / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// `3.2 Mbps` / `640 kbps`.
  static String bitrate(int bitsPerSecond) {
    if (bitsPerSecond <= 0) return 'unknown';
    if (bitsPerSecond >= 1000000) {
      return '${(bitsPerSecond / 1000000).toStringAsFixed(1)} Mbps';
    }
    return '${(bitsPerSecond / 1000).round()} kbps';
  }

  /// `1:04` / `12:03`.
  static String duration(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// `0:12.4` — used for frame timestamps, where tenths matter.
  static String preciseDuration(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    final tenths = (value.inMilliseconds.remainder(1000) / 100).floor();
    return '$minutes:$seconds.$tenths';
  }

  /// `1.24s` / `48ms`.
  static String elapsed(Duration value) {
    if (value.inMilliseconds < 1000) return '${value.inMilliseconds}ms';
    return '${(value.inMilliseconds / 1000).toStringAsFixed(2)}s';
  }
}
