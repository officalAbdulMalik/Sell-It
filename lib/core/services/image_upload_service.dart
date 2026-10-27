import 'dart:io';

import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'package:cell_it/core/localization/app_locale.dart';

/// Reusable service to upload a single image file to the backend.
///
/// Usage:
/// ```dart
/// final url = await ImageUploadService.upload(File('/path/to/image.jpg'));
/// ```
class ImageUploadService {
  ImageUploadService._(); // static-only class

  /// Uploads [imageFile] as multipart form-data to [ApiUrl.uploadImage].
  ///
  /// Returns the public URL string on success.
  /// Throws an [Exception] with a human-readable message on failure.
  static Future<String> upload(File imageFile, {String? filename}) async {
    final token = TokenManager.instance.getToken() ?? '';

    String mimeType = 'image/jpeg';
    String finalFilename = filename ?? imageFile.path.split('/').last;

    // Ensure the filename has an extension so the backend doesn't reject it
    if (!finalFilename.contains('.')) {
      finalFilename += '.jpg';
    }

    final ext = finalFilename.split('.').last.toLowerCase();
    if (ext == 'png')
      mimeType = 'image/png';
    else if (ext == 'gif')
      mimeType = 'image/gif';
    else if (ext == 'webp')
      mimeType = 'image/webp';

    final request =
        http.MultipartRequest('POST', Uri.parse(ApiUrl.uploadImages))
          ..headers['Authorization'] = 'Bearer $token'
          ..files.add(
            await http.MultipartFile.fromPath(
              'image', // form field name expected by the server
              imageFile.path,
              filename: finalFilename,
              contentType: MediaType.parse(mimeType),
            ),
          );

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    print('Image Upload API Response: $responseBody');
    final json = jsonDecode(responseBody) as Map<String, dynamic>;

    if (streamedResponse.statusCode >= 200 &&
        streamedResponse.statusCode < 300 &&
        json['success'] == true) {
      final url = json['url'] as String?;
      if (url == null || url.isEmpty) {
        throw Exception(AppLocale.tr.serverReturnedNoUrl);
      }
      return url;
    }

    throw Exception(json['message'] as String? ?? 'Image upload failed.');
  }
}
