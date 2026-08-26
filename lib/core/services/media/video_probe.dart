import 'dart:io';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/core/services/media/models/video_metadata.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/media_information.dart';
import 'package:ffmpeg_kit_flutter_new/stream_information.dart';

/// Reads a video's real properties with FFprobe.
///
/// This is the stage the old implementation was missing. Without duration
/// there is no way to space frames evenly or show a truthful percentage, and
/// without rotation, portrait clips from Android come out sideways.
class VideoProbe {
  Future<VideoMetadata> probe(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw MediaProcessingException('The selected video could not be found.');
    }

    final session = await FFprobeKit.getMediaInformation(path);
    final MediaInformation? information = session.getMediaInformation();

    if (information == null) {
      throw MediaProcessingException(
        'This file could not be read as a video.',
        details: path,
      );
    }

    final streams = information.getStreams();
    final videoStream = _firstVideoStream(streams);

    if (videoStream == null) {
      throw MediaProcessingException('The selected file has no video track.');
    }

    final durationMs = _durationMsOf(information, videoStream);
    if (durationMs <= 0) {
      throw MediaProcessingException(
        'The duration of this video could not be determined.',
      );
    }

    final width = videoStream.getWidth() ?? 0;
    final height = videoStream.getHeight() ?? 0;
    if (width <= 0 || height <= 0) {
      throw MediaProcessingException(
        'The dimensions of this video could not be determined.',
      );
    }

    StreamInformation? audioStream;
    for (final stream in streams) {
      if (stream.getType() == 'audio') {
        audioStream = stream;
        break;
      }
    }

    return VideoMetadata(
      path: path,
      sizeBytes: await file.length(),
      durationMs: durationMs,
      storedWidth: width,
      storedHeight: height,
      rotationDegrees: _rotationOf(videoStream),
      videoCodec: videoStream.getCodec() ?? 'unknown',
      frameRate: _parseFrameRate(videoStream.getAverageFrameRate()),
      bitrate:
          _parseInt(information.getBitrate()) ??
          _parseInt(videoStream.getBitrate()) ??
          0,
      colorTransfer: videoStream.getStringProperty('color_transfer'),
      colorPrimaries: videoStream.getStringProperty('color_primaries'),
      pixelFormat: videoStream.getStringProperty('pix_fmt'),
      audioCodec: audioStream?.getCodec(),
      audioSampleRate: _parseInt(audioStream?.getSampleRate()),
      audioChannels: _parseNum(
        audioStream?.getAllProperties()?['channels'],
      )?.toInt(),
    );
  }

  /// Picks the real video track, skipping cover-art streams that some
  /// containers expose as still-image "video".
  StreamInformation? _firstVideoStream(List<StreamInformation> streams) {
    const coverArtCodecs = {'mjpeg', 'png', 'bmp', 'gif'};
    StreamInformation? fallback;

    for (final stream in streams) {
      if (stream.getType() != 'video') continue;
      fallback ??= stream;
      final codec = stream.getCodec()?.toLowerCase() ?? '';
      if (!coverArtCodecs.contains(codec)) {
        return stream;
      }
    }
    return fallback;
  }

  int _durationMsOf(MediaInformation information, StreamInformation stream) {
    final formatDuration = _parseDouble(information.getDuration());
    if (formatDuration != null && formatDuration > 0) {
      return (formatDuration * 1000).round();
    }
    // FFprobe reports stream duration as a JSON *string*, so the typed
    // getter would throw rather than return null.
    final streamDuration = _parseNum(
      stream.getAllProperties()?['duration'],
    )?.toDouble();
    if (streamDuration != null && streamDuration > 0) {
      return (streamDuration * 1000).round();
    }
    return 0;
  }

  /// FFprobe reports rotation either as container side data (`side_data_list`)
  /// or as a legacy `rotate` tag, depending on how the file was written.
  int _rotationOf(StreamInformation stream) {
    num? raw;

    final properties = stream.getAllProperties();
    final dynamic sideDataList = properties?['side_data_list'];
    if (sideDataList is List) {
      for (final dynamic entry in sideDataList) {
        if (entry is Map && entry['rotation'] != null) {
          raw = _parseNum(entry['rotation']);
          break;
        }
      }
    }

    if (raw == null) {
      final dynamic tags = properties?['tags'];
      if (tags is Map) {
        raw = _parseNum(tags['rotate'] ?? tags['Rotate']);
      }
    }

    if (raw == null) return 0;

    // Rotation can arrive negative (-90) and off-grid; snap to a quarter turn.
    final quarterTurns = (raw / 90).round();
    final normalised = ((quarterTurns % 4) + 4) % 4;
    return normalised * 90;
  }

  /// Average frame rate arrives as a rational string such as `30000/1001`.
  double _parseFrameRate(String? value) {
    if (value == null || value.isEmpty) return 0;
    if (value.contains('/')) {
      final parts = value.split('/');
      final numerator = double.tryParse(parts.first) ?? 0;
      final denominator = parts.length > 1
          ? (double.tryParse(parts[1]) ?? 0)
          : 0;
      if (denominator == 0) return 0;
      return numerator / denominator;
    }
    return double.tryParse(value) ?? 0;
  }

  int? _parseInt(String? value) {
    if (value == null || value.isEmpty) return null;
    return int.tryParse(value) ?? double.tryParse(value)?.round();
  }

  double? _parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value);
  }

  num? _parseNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse(value.toString());
  }
}
