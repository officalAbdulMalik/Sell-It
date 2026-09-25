import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';

class MyAdDetailResponseModel {
  final bool success;
  final MyAdDetailDataModel? data;
  final AdAnalyticsModel? analytics;

  MyAdDetailResponseModel({required this.success, this.data, this.analytics});

  factory MyAdDetailResponseModel.fromJson(Map<String, dynamic> json) {
    return MyAdDetailResponseModel(
      success: json['success'] ?? false,
      data: json['data'] != null
          ? MyAdDetailDataModel.fromJson(json['data'])
          : null,
      analytics: json['analytics'] != null
          ? AdAnalyticsModel.fromJson(json['analytics'])
          : null,
    );
  }
}

class MyAdDetailDataModel {
  final String id;
  final String? adId;
  final AiAnalysisModel aiAnalysis;
  final AdUserModel? user;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String location;
  final Map<String, dynamic>? rawLocation;
  final List<String> extractedImages;
  final List<dynamic> additionalFields;
  final String status;
  final int clickCount;
  final int shareCount;
  final int chatCount;
  final int engagementScore;
  final String createdAt;
  final String updatedAt;

  MyAdDetailDataModel({
    required this.id,
    this.adId,
    required this.aiAnalysis,
    this.user,
    this.videoUrl,
    this.thumbnailUrl,
    this.location = 'No locations',
    this.rawLocation,
    required this.extractedImages,
    required this.additionalFields,
    required this.status,
    required this.clickCount,
    required this.shareCount,
    required this.chatCount,
    required this.engagementScore,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MyAdDetailDataModel.fromJson(Map<String, dynamic> json) {
    // No `aiAnalysis` wrapper in the listing schema — pass the whole object
    // through when it's missing so AiAnalysisModel reads the flat fields.
    final aiAnalysisJson = json['aiAnalysis'];
    final mediaJson = json['media'];

    return MyAdDetailDataModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? json['adId']?.toString() ?? '',
      adId: json['adId']?.toString(),
      aiAnalysis: AiAnalysisModel.fromJson(
        aiAnalysisJson is Map ? Map<String, dynamic>.from(aiAnalysisJson) : json,
      ),
      user: json['userId'] != null
          ? AdUserModel.fromJson(json['userId'])
          : null,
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
      location: json['location'] is String
          ? json['location']
          : (json['city'] as String? ??
                json['address'] as String? ??
                'No locations'),
      rawLocation: json['location'] is Map ? json['location'] : null,
      extractedImages: List<String>.from(json['extractedImages'] ?? []),
      // Consumers read raw `f['label']`/`f['value']` off this list; the
      // listing schema's attributes use `key` instead of `label`, so that
      // gets normalized here rather than touching every reader.
      additionalFields:
          ((json['attributes'] ??
                      json['additionalFields'] ??
                      (json['aiAnalysis'] != null
                          ? json['aiAnalysis']['additionalFields']
                          : null) ??
                      [])
                  as List)
              .map(
                (e) => e is Map
                    ? {
                        'label': e['label'] ?? e['key'],
                        'value': e['value'],
                      }
                    : e,
              )
              .toList(),
      status: json['status'] ?? 'active',
      clickCount: json['clickCount'] ?? 0,
      shareCount: json['shareCount'] ?? 0,
      chatCount: json['chatCount'] ?? 0,
      engagementScore: json['engagementScore'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class AdUserModel {
  final String id;
  final String name;
  final String email;
  final String createdAt;
  final int adsCount;

  AdUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt = '2022-01-01T00:00:00.000Z',
    this.adsCount = 0,
  });

  factory AdUserModel.fromJson(Map<String, dynamic> json) {
    return AdUserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? '2022-01-01T00:00:00.000Z',
      adsCount: json['adsCount'] ?? 0,
    );
  }
}

class AdAnalyticsModel {
  final int totalViews;
  final int clickCount;
  final int shareCount;
  final int chatCount;
  final int engagementScore;
  final int totalLeads;
  final int totalSaves;
  final String conversionRate;

  /// 7 values (Mon–Sun) for the weekly views chart.
  final List<double> weeklyViews;

  AdAnalyticsModel({
    required this.totalViews,
    required this.clickCount,
    required this.shareCount,
    required this.chatCount,
    required this.engagementScore,
    required this.totalLeads,
    required this.totalSaves,
    required this.conversionRate,
    required this.weeklyViews,
  });

  factory AdAnalyticsModel.fromJson(Map<String, dynamic> json) {
    // Parse weekly views — backend may return as "weeklyViews", "weeklyData",
    // or a nested "weekly" list. All fallback to an empty list gracefully.
    final rawWeekly =
        json['weeklyViews'] ?? json['weeklyData'] ?? json['weekly'] ?? [];
    final List<double> parsedWeekly = (rawWeekly as List)
        .map<double>((v) => (v as num).toDouble())
        .toList();

    return AdAnalyticsModel(
      totalViews: json['totalViews'] ?? json['viewCount'] ?? 0,
      clickCount: json['clickCount'] ?? 0,
      shareCount: json['shareCount'] ?? 0,
      chatCount: json['chatCount'] ?? 0,
      engagementScore: json['engagementScore'] ?? 0,
      totalLeads: json['totalLeads'] ?? 0,
      totalSaves: json['totalSaves'] ?? json['saveCount'] ?? 0,
      conversionRate: json['conversionRate'] ?? '0.0%',
      weeklyViews: parsedWeekly,
    );
  }
}
