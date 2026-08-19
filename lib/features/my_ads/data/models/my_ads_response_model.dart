import 'package:intl/intl.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';

class MyAdsResponseModel {
  final bool success;
  final MyAdsOverview overview;
  final List<MyAdItemModel> ads;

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
              ?.map((e) => MyAdItemModel.fromJson(e))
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

  factory AiAnalysisModel.fromJson(Map<String, dynamic> json) {
    return AiAnalysisModel(
      suggestedTitle: json['suggestedTitle'] ?? '',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      detectedCondition: json['detectedCondition'] ?? '',
      estimatedMarketPrice: (json['estimatedMarketPrice'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      year: json['year'] ?? '',
      processor: json['processor'] ?? '',
      memory: json['memory'] ?? '',
      storage: json['storage'] ?? '',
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
    return MyAdItemModel(
      aiAnalysis: AiAnalysisModel.fromJson(json['aiAnalysis'] ?? {}),
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      videoUrl: json['videoUrl'],
      thumbnailUrl: json['thumbnailUrl'],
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
      imageUrl: (thumbnailUrl != null && thumbnailUrl!.isNotEmpty)
          ? thumbnailUrl!
          : (extractedImages.isNotEmpty ? extractedImages.first : ''),
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      status: status,
      views: viewCount,
      likes: saveCount,
      comments: chatCount,
      shares: shareCount,
      badge: null,
      condition: aiAnalysis.detectedCondition,
      rejectionTitle: null,
      rejectionReason: null,
    );
  }
}
