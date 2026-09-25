import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/services/media/listing_upload_service.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';

class ListingUploadRepository {
  final ListingUploadService _uploadService;

  ListingUploadRepository({required ListingUploadService uploadService})
    : _uploadService = uploadService;

  /// Requests pre-signed upload URLs from the server.
  Future<ListingUploadSignResponse> requestUploadSign({
    int frameCount = 8,
    bool includeAudio = true,
    bool includeVideo = false,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await http.post(
      Uri.parse(ApiUrl.listingUploadSign),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'frameCount': frameCount,
        'includeAudio': includeAudio,
        'includeVideo': includeVideo,
      }),
    );

    debugPrint('=== LISTING_UPLOAD_SIGN === Status: ${response.statusCode}');
    debugPrint('=== LISTING_UPLOAD_SIGN === Body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to sign upload URLs: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    final signJson =
        decoded is Map && decoded['data'] is Map
            ? Map<String, dynamic>.from(decoded['data'] as Map)
            : Map<String, dynamic>.from(decoded as Map);

    return ListingUploadSignResponse.fromJson(signJson);
  }

  /// Pushes every media file (frames, audio) straight to cloud storage.
  Future<void> uploadMedia({
    required MediaPipelineResult media,
    required ListingUploadSignResponse sign,
    void Function(double progress, String status)? onProgress,
    bool includeVideo = false,
  }) async {
    await _uploadService.upload(
      media: media,
      sign: sign,
      includeVideo: includeVideo,
      onProgress: onProgress,
    );

    debugPrint(
      '=== LISTING_UPLOAD_DONE === All files uploaded for adId: ${sign.adId}',
    );
    debugPrint(
      '=== LISTING_UPLOAD_DONE === Will call /listing/generate with: '
      '${jsonEncode({'adId': sign.adId, 'frameKeys': sign.frameKeys, 'thumbnailKey': sign.thumbnailKey, 'audioKey': sign.audioKey, 'videoKey': sign.videoKey})}',
    );
  }

  /// Signs and uploads a thumbnail image for an existing ad, returning the thumbnail key.
  Future<String> uploadThumbnail({
    required String adId,
    required String localPath,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';
    final signUrl = ApiUrl.uploadSignFor(adId);
    debugPrint('=== THUMBNAIL_UPLOAD_SIGN === URL: $signUrl');

    final signResponse = await http.post(
      Uri.parse(signUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'type': 'thumbnail'}),
    );

    debugPrint(
      '=== THUMBNAIL_UPLOAD_SIGN === Status: ${signResponse.statusCode}',
    );
    debugPrint('=== THUMBNAIL_UPLOAD_SIGN === Body: ${signResponse.body}');

    if (signResponse.statusCode < 200 || signResponse.statusCode >= 300) {
      throw Exception('Could not get an upload URL for the thumbnail.');
    }

    final decoded = jsonDecode(signResponse.body);
    final signJson =
        decoded is Map && decoded['data'] is Map
            ? Map<String, dynamic>.from(decoded['data'] as Map)
            : Map<String, dynamic>.from(decoded as Map);

    final uploadUrl = (signJson['url'] ?? signJson['uploadUrl'])?.toString();
    final key = (signJson['key'] ?? signJson['thumbnailKey'])?.toString();

    if (uploadUrl == null || uploadUrl.isEmpty || key == null || key.isEmpty) {
      throw Exception('Thumbnail sign response is missing url/key.');
    }

    final ext = p.extension(localPath).toLowerCase();
    final contentType = ext == '.png' ? 'image/png' : 'image/jpeg';
    final bytes = await File(localPath).readAsBytes();

    final uploadResponse = await http.put(
      Uri.parse(uploadUrl),
      headers: {'Content-Type': contentType},
      body: bytes,
    );

    debugPrint(
      '=== THUMBNAIL_UPLOAD === Status: ${uploadResponse.statusCode}',
    );

    if (uploadResponse.statusCode < 200 || uploadResponse.statusCode >= 300) {
      throw Exception(
        'Thumbnail upload failed (${uploadResponse.statusCode}).',
      );
    }

    return key;
  }
}

