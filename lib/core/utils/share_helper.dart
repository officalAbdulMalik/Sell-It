import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  ShareHelper._();

  /// Shares an ad by downloading its main image and sharing it explicitly using Share.shareXFiles.
  /// If [imageUrl] is empty, it falls back to sharing plain text.
  static Future<void> shareAd({
    required BuildContext context,
    required String imageUrl,
    required String text,
  }) async {
    if (imageUrl.isEmpty) {
      Share.share(text);
      return;
    }

    bool isDialogShowing = true;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      ).then((_) {
        isDialogShowing = false;
      });

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/share_ad_image.jpg');

      final request = await HttpClient().getUrl(Uri.parse(imageUrl));
      final response = await request.close();

      final bytes = <int>[];
      await for (var chunk in response) {
        bytes.addAll(chunk);
      }

      await file.writeAsBytes(bytes);

      if (isDialogShowing && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        isDialogShowing = false;
      }

      await Share.shareXFiles([XFile(file.path)], text: text);
    } catch (e) {
      if (isDialogShowing && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        isDialogShowing = false;
      }
      Share.share(text);
    }
  }
}
