import 'package:intl/intl.dart';
import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';

class MyAdsResponseModel {
  final bool success;
  final MyAdsOverview overview;
  final List<MyAdModel> ads;

  MyAdsResponseModel({
    required this.success,
    required this.overview,
    required this.ads,
  });

  factory MyAdsResponseModel.fromJson(Map<String, dynamic> json) {
    return MyAdsResponseModel(
      success: json['success'] ?? false,
      overview: MyAdsOverview.fromJson(json['overview'] ?? {}),
      ads:
          (json['ads'] as List?)
              ?.map((e) => MyAdModel.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e)))
              .toList() ??
          [],
    );
  }
}

class MyAdsOverview {
  final int totalViews;
  final int totalClicks;
  final int totalSaves;
  final int totalChats;
  final int totalLeads;
  final String conversionRate;

  MyAdsOverview({
    required this.totalViews,
    required this.totalClicks,
    required this.totalSaves,
    required this.totalChats,
    required this.totalLeads,
    required this.conversionRate,
  });

  factory MyAdsOverview.fromJson(Map<String, dynamic> json) {
    return MyAdsOverview(
      totalViews: json['totalViews'] ?? 0,
      totalClicks: json['totalClicks'] ?? 0,
      totalSaves: json['totalSaves'] ?? 0,
      totalChats: json['totalChats'] ?? 0,
      totalLeads: json['totalLeads'] ?? 0,
      conversionRate: json['conversionRate'] ?? '0%',
    );
  }
}

class AiAnalysisModel {
  final String suggestedTitle;
  final String brand;
  final String model;
  final String detectedCondition;
  final double estimatedMarketPrice;
  final String category;
  final String description;
  final String year;
  final String processor;
  final String memory;
  final String storage;

  AiAnalysisModel({
    required this.suggestedTitle,
    required this.brand,
    required this.model,
    required this.detectedCondition,
    required this.estimatedMarketPrice,
    required this.category,
    required this.description,
    required this.year,
    required this.processor,
    required this.memory,
    required this.storage,
  });

  /// Accepts both the old flat buyback shape and the current listing schema
  /// (`title`/`description` as `{en, ur, ...}` locale maps, `price:
  /// {amount, ...}`, `category: {id, path, ...}`, brand/model pulled out of
  /// the free-form `attributes: [{key, value}]` list).
  factory AiAnalysisModel.fromJson(Map<String, dynamic> json) {
    final priceJson = json['price'];
    final categoryJson = json['category'];
    final attributes =
        ((json['attributes'] ?? json['additionalFields']) as List?)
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

    return AiAnalysisModel(
      suggestedTitle: title is Map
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
          : ((json['estimatedMarketPrice'] as num?)?.toDouble() ?? 0),
      category: categoryJson is Map
          ? (categoryJson['path']?.toString() ??
                categoryJson['id']?.toString() ??
                '')
          : categoryJson?.toString() ?? '',
      description: json['description'] is Map
          ? localizedText(json['description'])
          : json['description']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      processor: json['processor']?.toString() ?? '',
      memory: json['memory']?.toString() ?? '',
      storage: json['storage']?.toString() ?? '',
    );
  }
}

class MyAdItemModel {
  final AiAnalysisModel aiAnalysis;
  final String id;
  final String userId;
  final String? videoUrl;
  final String? thumbnailUrl;
  final List<String> extractedImages;
  final String status;
  final int clickCount;
  final int shareCount;
  final int chatCount;
  final int saveCount;
  final int viewCount;
  final int engagementScore;
  final String createdAt;
  final String updatedAt;
  final String city;
  final String address;

  MyAdItemModel({
    required this.aiAnalysis,
    required this.id,
    required this.userId,
    this.videoUrl,
    this.thumbnailUrl,
    required this.extractedImages,
    required this.status,
    required this.clickCount,
    required this.shareCount,
    required this.chatCount,
    required this.saveCount,
    required this.viewCount,
    required this.engagementScore,
    required this.createdAt,
    required this.updatedAt,
    required this.city,
    required this.address,
  });

  factory MyAdItemModel.fromJson(Map<String, dynamic> json) {
    // No `aiAnalysis` wrapper in the listing schema — fields sit directly on
    // the ad object. Support both shapes during rollout.
    final aiAnalysisJson = json['aiAnalysis'];
    final userIdJson = json['userId'];
    final mediaJson = json['media'];

    return MyAdItemModel(
      aiAnalysis: AiAnalysisModel.fromJson(
        aiAnalysisJson is Map ? Map<String, dynamic>.from(aiAnalysisJson) : json,
      ),
      id: json['_id']?.toString() ?? json['id']?.toString() ?? json['adId']?.toString() ?? '',
      // The listing schema nests this as {_id, name}; the old shape was a
      // plain string id.
      userId: userIdJson is Map
          ? (userIdJson['_id']?.toString() ?? '')
          : userIdJson?.toString() ?? '',
      videoUrl:
          (mediaJson is Map ? (mediaJson['video'] ?? mediaJson['videoUrl'])?.toString() : null) ??
          json['videoUrl']?.toString() ??
          json['video']?.toString() ??
          json['video_url']?.toString() ??
          (aiAnalysisJson is Map ? (aiAnalysisJson['videoUrl'] ?? aiAnalysisJson['video'])?.toString() : null),
      thumbnailUrl:
          (mediaJson is Map ? (mediaJson['thumbnail'] ?? mediaJson['thumbnailUrl'])?.toString() : null) ??
          json['thumbnailUrl']?.toString() ??
          json['thumbnail']?.toString() ??
          json['imageUrl']?.toString(),
      extractedImages: List<String>.from(json['extractedImages'] ?? []),
      status: json['status'] ?? 'active',
      clickCount: json['clickCount'] ?? 0,
      shareCount: json['shareCount'] ?? 0,
      chatCount: json['chatCount'] ?? 0,
      saveCount: json['saveCount'] ?? 0,
      viewCount: json['viewCount'] ?? 0,
      engagementScore: json['engagementScore'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      city: json['city'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }

  MyAdModel toMyAdModel() {
    String formattedDate = '';
    try {
      if (createdAt.isNotEmpty) {
        final parsedDate = DateTime.parse(createdAt);
        formattedDate = DateFormat('MMM d').format(parsedDate);
      }
    } catch (_) {}

    return MyAdModel(
      id: id,
      title: aiAnalysis.suggestedTitle.isNotEmpty
          ? aiAnalysis.suggestedTitle
          : 'No Title',
      price: formatPrice(aiAnalysis.estimatedMarketPrice),
      location: city.isNotEmpty
          ? city
          : (address.isNotEmpty ? address : 'No locations'),
      date: formattedDate,
      category: aiAnalysis.category.isNotEmpty
          ? aiAnalysis.category
          : 'Uncategorized',
      adNumber: id.length > 5 ? '#${id.substring(id.length - 5)}' : '#$id',
      media: MyAdMedia(
        video: videoUrl ?? '',
        thumbnail: (thumbnailUrl != null && thumbnailUrl!.isNotEmpty)
            ? thumbnailUrl!
            : (extractedImages.isNotEmpty ? extractedImages.first : ''),
      ),
      status: status,
      views: viewCount,
      likes: saveCount,
      comments: chatCount,
      shares: shareCount,
      clickCount: clickCount,
      engagementScore: engagementScore,
      description: aiAnalysis.description,
      city: city,
      address: address,
      extractedImages: extractedImages,
      badge: null,
      condition: aiAnalysis.detectedCondition,
      rejectionTitle: null,
      rejectionReason: null,
    );
  }
}
