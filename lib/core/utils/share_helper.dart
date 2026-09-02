import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  ShareHelper._();

  /// Shares an ad content safely with non-zero sharePositionOrigin for iPad/Tablet.
  /// No blocking loading dialogs are shown.
  static Future<void> shareAd({
    required BuildContext context,
    required String imageUrl,
    required String text,
    Rect? sharePositionOrigin,
  }) async {
    final origin = sharePositionOrigin ?? _getSafeOrigin(context);

    try {
      if (imageUrl.isNotEmpty) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/share_ad_image.jpg');

        final request = await HttpClient()
            .getUrl(Uri.parse(imageUrl))
            .timeout(const Duration(seconds: 3));
        final response = await request.close();

        final bytes = <int>[];
        await for (var chunk in response) {
          bytes.addAll(chunk);
        }

        if (bytes.isNotEmpty) {
          await file.writeAsBytes(bytes);
          await Share.shareXFiles(
            [XFile(file.path)],
            text: text,
            sharePositionOrigin: origin,
          );
          return;
        }
      }
    } catch (_) {
      // If image download fails or times out, fall back directly to text sharing
    }

    await Share.share(
      text,
      sharePositionOrigin: origin,
    );
  }

  static Rect _getSafeOrigin(BuildContext context) {
    try {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null &&
          box.hasSize &&
          box.size.width > 0 &&
          box.size.height > 0) {
        return box.localToGlobal(Offset.zero) & box.size;
      }
    } catch (_) {}
    final size = MediaQuery.of(context).size;
    return Rect.fromLTWH(
      size.width / 4,
      size.height / 4,
      size.width / 2,
      size.height / 2,
    );
  }
}
