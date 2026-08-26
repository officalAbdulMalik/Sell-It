import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// One scratch directory per pipeline run.
///
/// The previous implementation created `frames_<timestamp>/` folders in the
/// temp directory and never removed them, so every ad the user started leaked
/// a few megabytes forever. Every artefact now lives under a single job
/// directory that can be deleted as a unit, and stale jobs are swept on the
/// next run.
class MediaJobWorkspace {
  static const String _rootFolderName = 'ad_media_jobs';

  final Directory directory;

  const MediaJobWorkspace._(this.directory);

  String get path => directory.path;

  static Future<Directory> _root() async {
    final temp = await getTemporaryDirectory();
    final root = Directory(p.join(temp.path, _rootFolderName));
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    return root;
  }

  static Future<MediaJobWorkspace> create() async {
    final root = await _root();
    final id =
        '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(0xFFFFFF)}';
    final directory = Directory(p.join(root.path, 'job_$id'));
    await directory.create(recursive: true);
    return MediaJobWorkspace._(directory);
  }

  /// Absolute path for a file inside this job.
  String file(String name) => p.join(directory.path, name);

  /// Creates and returns a sub-directory of this job.
  Future<Directory> subDirectory(String name) async {
    final dir = Directory(p.join(directory.path, name));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> delete() => deleteAt(directory.path);

  /// Deletes a job directory by path. Safe to call more than once.
  static Future<void> deleteAt(String jobPath) async {
    try {
      final dir = Directory(jobPath);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {
      // Nothing actionable: temp cleanup must never break the flow.
    }
  }

  /// Removes job directories older than [maxAge]. Called at the start of every
  /// run so an app that crashed mid-job still frees its space eventually.
  static Future<void> sweep({
    Duration maxAge = const Duration(hours: 24),
  }) async {
    try {
      final root = await _root();
      final cutoff = DateTime.now().subtract(maxAge);
      // Async I/O: this runs on the first frame of the progress screen, so it
      // must not block the UI isolate.
      final entries = await root
          .list()
          .where((entity) => entity is Directory)
          .cast<Directory>()
          .toList();

      for (final dir in entries) {
        try {
          final stat = await dir.stat();
          if (stat.modified.isBefore(cutoff)) {
            await dir.delete(recursive: true);
          }
        } catch (_) {
          // Skip directories that are locked or already gone.
        }
      }
    } catch (_) {
      // Temp directory unavailable: not worth surfacing.
    }
  }
}
