import 'dart:async';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:ffmpeg_kit_flutter_new/statistics.dart';

typedef FfmpegProgressCallback = void Function(double fraction);

/// Thin, cancellable wrapper around a single FFmpeg invocation.
///
/// Two things this buys over calling `FFmpegKit.execute` directly:
///
/// * **Arguments, not a command string.** `execute` splits on spaces, so any
///   path containing a space silently produces a broken command. Passing an
///   argument list removes that whole class of bug.
/// * **Real progress and real cancellation.** The async API reports encoder
///   statistics (`time` in ms), which divided by the clip duration is an
///   honest percentage, and it hands back a session id that can be cancelled
///   when the user leaves the screen.
class FfmpegRunner {
  int? _activeSessionId;
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  /// Runs FFmpeg and completes when the session finishes.
  ///
  /// [totalDurationMs] enables progress reporting; pass null for operations
  /// that are effectively instant (single frame grabs, stream copies).
  Future<void> run(
    List<String> arguments, {
    int? totalDurationMs,
    FfmpegProgressCallback? onProgress,
  }) async {
    if (_cancelled) {
      throw const MediaProcessingCancelledException();
    }

    final completer = Completer<FFmpegSession>();

    final session = await FFmpegKit.executeWithArgumentsAsync(
      arguments,
      (FFmpegSession completedSession) {
        if (!completer.isCompleted) {
          completer.complete(completedSession);
        }
      },
      null,
      (Statistics statistics) {
        if (onProgress == null ||
            totalDurationMs == null ||
            totalDurationMs <= 0) {
          return;
        }
        final fraction = statistics.getTime() / totalDurationMs;
        onProgress(fraction.clamp(0.0, 1.0).toDouble());
      },
    );

    _activeSessionId = session.getSessionId();

    // cancel() may have landed while the session was starting, when there was
    // no id to cancel yet. Re-check now that there is one.
    if (_cancelled) {
      await FFmpegKit.cancel(_activeSessionId);
    }

    final FFmpegSession finished;
    try {
      finished = await completer.future;
    } finally {
      _activeSessionId = null;
    }

    final returnCode = await finished.getReturnCode();

    if (ReturnCode.isCancel(returnCode) || _cancelled) {
      throw const MediaProcessingCancelledException();
    }

    if (!ReturnCode.isSuccess(returnCode)) {
      throw MediaProcessingException(
        'FFmpeg failed with code ${returnCode?.getValue()}.',
        details: await _tailOfLogs(finished),
      );
    }
  }

  /// Clears the cancellation latch so the runner can be used for a new job.
  void reset() {
    _cancelled = false;
    _activeSessionId = null;
  }

  /// Cancels the running session, if any, and blocks further runs.
  Future<void> cancel() async {
    _cancelled = true;
    final sessionId = _activeSessionId;
    if (sessionId != null) {
      await FFmpegKit.cancel(sessionId);
    }
  }

  /// Throws if the job was cancelled between stages.
  void ensureActive() {
    if (_cancelled) {
      throw const MediaProcessingCancelledException();
    }
  }

  Future<String> _tailOfLogs(FFmpegSession session) async {
    try {
      final dynamic output = await session.getOutput();
      final String logs = output is String ? output : '';
      if (logs.isEmpty) return '';
      final trimmed = logs.trim();
      return trimmed.length <= 400
          ? trimmed
          : trimmed.substring(trimmed.length - 400);
    } on Object catch (error) {
      return 'log unavailable: $error';
    }
  }
}
