/// Parsed response of `POST /api/listing/upload/sign`: a fresh [adId] plus
/// one pre-signed PUT URL per file the app is about to upload directly to
/// storage, and the storage keys the server will need back later.
class ListingUploadSignResponse {
  final String adId;

  /// Pre-signed PUT URLs for the frame JPEGs, keyed by index as a string
  /// ("0".."frameCount-1"), matching [frameKeys] order.
  final Map<String, String> frameUrls;

  final String? audioUrl;
  final String videoUrl;
  final String thumbnailUrl;

  final List<String> frameKeys;
  final String audioKey;
  final String videoKey;
  final String thumbnailKey;

  const ListingUploadSignResponse({
    required this.adId,
    required this.frameUrls,
    required this.audioUrl,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.frameKeys,
    required this.audioKey,
    required this.videoKey,
    required this.thumbnailKey,
  });

  factory ListingUploadSignResponse.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'] is Map
        ? Map<String, dynamic>.from(json['urls'] as Map)
        : <String, dynamic>{};
    final frameUrlsJson = urls['frames'] is Map
        ? Map<String, dynamic>.from(urls['frames'] as Map)
        : <String, dynamic>{};

    return ListingUploadSignResponse(
      adId: json['adId']?.toString() ?? '',
      frameUrls: frameUrlsJson.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      ),
      audioUrl: urls['audio']?.toString(),
      videoUrl: urls['video']?.toString() ?? '',
      thumbnailUrl: urls['thumbnail']?.toString() ?? '',
      frameKeys: (json['frameKeys'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      audioKey: json['audioKey']?.toString() ?? '',
      videoKey: json['videoKey']?.toString() ?? '',
      thumbnailKey: json['thumbnailKey']?.toString() ?? '',
    );
  }
}
