import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/thumbnail_resolver.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';

class AiAnalysis {
  final String suggestedTitle;
  final String brand;
  final String model;
  final String detectedCondition;
  final double estimatedMarketPrice;
  final String category;
  final String description;
  final List<AdDetailsAdditionalField> additionalFields;

  const AiAnalysis({
    required this.suggestedTitle,
    required this.brand,
    required this.model,
    required this.detectedCondition,
    required this.estimatedMarketPrice,
    required this.category,
    required this.description,
    this.additionalFields = const [],
  });

  /// Accepts both the old flat buyback shape (`suggestedTitle`, `brand`,
  /// `model`, `category` as a plain string, `estimatedMarketPrice`) and the
  /// current listing schema (`title`/`description` as `{en, ur, ...}` locale
  /// maps, `price: {amount, ...}`, `category: {id, path, ...}`, and a
  /// free-form `attributes: [{key, value}]` list instead of a fixed device
  /// schema — brand/model are pulled out of it since callers expect them as
  /// dedicated fields).
  factory AiAnalysis.fromJson(Map<String, dynamic> json) {
    final priceJson = json['price'];
    final categoryJson = json['category'];
    final attributes = ((json['attributes'] ?? json['additionalFields'])
            as List?)
        ?.whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList() ??
        const <Map<String, dynamic>>[];

    String attributeValue(String key) {
      for (final attr in attributes) {
        if (attr['key']?.toString().toLowerCase() == key.toLowerCase()) {
          return attr['value']?.toString() ?? '';
        }
      }
      return '';
    }

    final title = json['title'];
    final hasLocalizedTitle = title is Map;

    return AiAnalysis(
      suggestedTitle: hasLocalizedTitle
          ? localizedText(title)
          : (json['suggestedTitle']?.toString() ?? title?.toString() ?? ''),
      brand: json['brand']?.toString() ?? attributeValue('Brand'),
      model: json['model']?.toString() ?? attributeValue('Model'),
      detectedCondition:
          json['detectedCondition']?.toString() ??
          json['condition']?.toString() ??
          '',
      estimatedMarketPrice: priceJson is Map
          ? ((priceJson['amount'] as num?)?.toDouble() ?? 0)
          : (json['estimatedMarketPrice'] as num?)?.toDouble() ?? 0,
      category: categoryJson is Map
          ? (categoryJson['path']?.toString() ??
                categoryJson['id']?.toString() ??
                '')
          : categoryJson?.toString() ?? '',
      description: json['description'] is Map
          ? localizedText(json['description'])
          : json['description']?.toString() ?? '',
      additionalFields: attributes
          .map(AdDetailsAdditionalField.fromJson)
          .toList(),
    );
  }
}

class FeedItemUser {
  final String id;
  final String name;
  final String email;
  final String? phone;

  const FeedItemUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  factory FeedItemUser.fromJson(Map<String, dynamic> json) => FeedItemUser(
    id: json['_id'] as String? ?? json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone']?.toString() ??
        json['phoneNumber']?.toString() ??
        json['mobile']?.toString(),
  );
}

class FeedItemModel {
  final String id;
  final AiAnalysis aiAnalysis;
  final FeedItemUser user;
  final String? videoUrl;
  final String? thumbnailUrl;
  final List<String> extractedImages;
  final List<AdDetailsAdditionalField> additionalFields;
  final String status;
  final int clickCount;
  final int shareCount;
  final int chatCount;
  final int engagementScore;
  final String createdAt;
  final String city;
  final String address;

  const FeedItemModel({
    required this.id,
    required this.aiAnalysis,
    required this.user,
    this.videoUrl,
    this.thumbnailUrl,
    required this.extractedImages,
    this.additionalFields = const [],
    required this.status,
    required this.clickCount,
    required this.shareCount,
    required this.chatCount,
    required this.engagementScore,
    required this.createdAt,
    this.city = '',
    this.address = '',
  });

  String get firstImage {
    if (thumbnailUrl != null && thumbnailUrl!.isNotEmpty) {
      return thumbnailUrl!;
    }
    return extractedImages.isNotEmpty ? extractedImages.first : '';
  }

  String get displayTitle =>
      aiAnalysis.suggestedTitle.isNotEmpty ? aiAnalysis.suggestedTitle : 'Item';

  String get displayPrice => aiAnalysis.estimatedMarketPrice > 0
      ? formatPrice(aiAnalysis.estimatedMarketPrice)
      : 'Price on Request';

  String get category => aiAnalysis.category;

  String get location {
    if (city.isNotEmpty && address.isNotEmpty) {
      if (address.toLowerCase().contains(city.toLowerCase())) {
        return address;
      }
      return '$city, $address';
    }
    if (city.isNotEmpty) return city;
    if (address.isNotEmpty) return address;
    return 'Pakistan';
  }

  String get timeAgo {
    if (createdAt.isEmpty) return '';
    try {
      final date = DateTime.parse(createdAt).toLocal();
      final diff = DateTime.now().difference(date);
      if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
      if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
      return 'Just now';
    } catch (e) {
      return '';
    }
  }

  factory FeedItemModel.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final FeedItemUser user = userId is Map<String, dynamic>
        ? FeedItemUser.fromJson(userId)
        : const FeedItemUser(id: '', name: 'Unknown', email: '');

    // The listing schema has no `aiAnalysis` wrapper — title/description/
    // condition/price/category/attributes sit directly on the ad object.
    // The old buyback-style shape nested them under `aiAnalysis`; support
    // both so a mixed rollout doesn't break either.
    final aiAnalysisJson = json['aiAnalysis'];

    final mediaJson = json['media'];
    final videoUrl =
        (mediaJson is Map ? mediaJson['video']?.toString() : null) ??
        json['videoUrl']?.toString();
    final thumbnailUrl =
        (mediaJson is Map ? resolveThumbnailField(mediaJson['thumbnail']) : null) ??
        resolveThumbnailField(json['thumbnailUrl']);

    return FeedItemModel(
      id: json['adId']?.toString() ?? json['_id']?.toString() ?? '',
      aiAnalysis: AiAnalysis.fromJson(
        aiAnalysisJson is Map<String, dynamic> ? aiAnalysisJson : json,
      ),
      user: user,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      extractedImages:
          (json['extractedImages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      additionalFields:
          ((json['attributes'] ?? json['additionalFields']) as List?)
              ?.whereType<Map>()
              .map(
                (e) => AdDetailsAdditionalField.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
      status: json['status'] as String? ?? '',
      clickCount: (json['clickCount'] as num?)?.toInt() ?? 0,
      shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
      chatCount: (json['chatCount'] as num?)?.toInt() ?? 0,
      engagementScore: (json['engagementScore'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] as String? ?? '',
      city: json['city'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }

  FeedItemModel copyWith({
    String? id,
    AiAnalysis? aiAnalysis,
    FeedItemUser? user,
    String? videoUrl,
    String? thumbnailUrl,
    List<String>? extractedImages,
    String? status,
    int? clickCount,
    int? shareCount,
    int? chatCount,
    int? engagementScore,
    String? createdAt,
    String? city,
    String? address,
  }) {
    return FeedItemModel(
      id: id ?? this.id,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      user: user ?? this.user,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      extractedImages: extractedImages ?? this.extractedImages,
      status: status ?? this.status,
      clickCount: clickCount ?? this.clickCount,
      shareCount: shareCount ?? this.shareCount,
      chatCount: chatCount ?? this.chatCount,
      engagementScore: engagementScore ?? this.engagementScore,
      createdAt: createdAt ?? this.createdAt,
      city: city ?? this.city,
      address: address ?? this.address,
    );
  }
}

class HomeFeedResponse {
  final bool success;
  final List<FeedItemModel> recentlyViewed;
  final List<FeedItemModel> popularProducts;

  const HomeFeedResponse({
    required this.success,
    required this.recentlyViewed,
    required this.popularProducts,
  });

  factory HomeFeedResponse.fromJson(Map<String, dynamic> json) =>
      HomeFeedResponse(
        success: json['success'] as bool? ?? false,
        recentlyViewed:
            (json['recentlyViewed'] as List<dynamic>?)
                ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        popularProducts:
            (json['popularProducts'] as List<dynamic>?)
                ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
