import 'package:cell_it/core/utils/thumbnail_resolver.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';
export 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart'
    show AdWeeklyDataModel;

class MyAdDetailResponseModel {
  final bool success;
  final MyAdDetailDataModel? data;
  final AdAnalyticsModel? analytics;
  final List<AdWeeklyDataModel> weeklyData;

  MyAdDetailResponseModel({
    required this.success,
    this.data,
    this.analytics,
    this.weeklyData = const [],
  });

  factory MyAdDetailResponseModel.fromJson(dynamic rawJson) {
    if (rawJson is! Map) {
      return MyAdDetailResponseModel(success: false);
    }
    final json = Map<String, dynamic>.from(rawJson);

    dynamic findWeekly(dynamic map) {
      if (map is! Map) return null;
      return map['weeklyData'] ??
          map['weekly_data'] ??
          map['weeklyViews'] ??
          map['weekly_views'] ??
          map['weekly'] ??
          map['weeklyStats'] ??
          map['weekly_stats'];
    }

    final rawWeekly =
        findWeekly(json) ??
        findWeekly(json['analytics']) ??
        findWeekly(json['data']) ??
        (json['data'] is Map ? findWeekly(json['data']['analytics']) : null);

    final List<AdWeeklyDataModel> parsedWeekly = [];
    if (rawWeekly is List) {
      for (final e in rawWeekly) {
        parsedWeekly.add(AdWeeklyDataModel.fromDynamic(e));
      }
    }

    final analyticsJson = json['analytics'] is Map
        ? json['analytics']
        : (json['data'] is Map && json['data']['analytics'] is Map
              ? json['data']['analytics']
              : null);

    final analyticsModel = analyticsJson != null
        ? AdAnalyticsModel.fromJson(
            Map<String, dynamic>.from(analyticsJson),
            weeklyDataList: parsedWeekly,
          )
        : (parsedWeekly.isNotEmpty
              ? AdAnalyticsModel(
                  totalViews: 0,
                  clickCount: 0,
                  shareCount: 0,
                  chatCount: 0,
                  engagementScore: 0,
                  totalLeads: 0,
                  totalSaves: 0,
                  conversionRate: '0.0%',
                  weeklyViews: parsedWeekly
                      .map((e) => e.views.toDouble())
                      .toList(),
                  weeklyData: parsedWeekly,
                )
              : null);

    final dataJson = json['data'] is Map
        ? json['data']
        : (json['_id'] != null || json['id'] != null ? json : null);

    MyAdDetailDataModel? dataModel;
    if (dataJson != null) {
      try {
        dataModel = MyAdDetailDataModel.fromJson(
          Map<String, dynamic>.from(dataJson),
        );
      } catch (_) {}
    }

    return MyAdDetailResponseModel(
      success:
          json['success'] == true ||
          json['success']?.toString().toLowerCase() == 'true' ||
          json['status'] == 'success' ||
          (dataModel != null ||
              parsedWeekly.isNotEmpty ||
              analyticsModel != null),
      data: dataModel,
      analytics: analyticsModel,
      weeklyData: parsedWeekly.isNotEmpty
          ? parsedWeekly
          : (analyticsModel?.weeklyData ?? const []),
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
    String? location,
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
  }) : location = location ?? AppLocale.tr.noLocations;

  factory MyAdDetailDataModel.fromJson(Map<String, dynamic> json) {
    // No `aiAnalysis` wrapper in the listing schema — pass the whole object
    // through when it's missing so AiAnalysisModel reads the flat fields.
    final aiAnalysisJson = json['aiAnalysis'];
    final mediaJson = json['media'];

    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return MyAdDetailDataModel(
      id:
          json['_id']?.toString() ??
          json['id']?.toString() ??
          json['adId']?.toString() ??
          '',
      adId: json['adId']?.toString(),
      aiAnalysis: AiAnalysisModel.fromJson(
        aiAnalysisJson is Map
            ? Map<String, dynamic>.from(aiAnalysisJson)
            : json,
      ),
      user: json['userId'] is Map
          ? AdUserModel.fromJson(Map<String, dynamic>.from(json['userId']))
          : (json['user'] is Map
                ? AdUserModel.fromJson(Map<String, dynamic>.from(json['user']))
                : null),
      videoUrl:
          (mediaJson is Map
              ? (mediaJson['video'] ?? mediaJson['videoUrl'])?.toString()
              : null) ??
          json['videoUrl']?.toString() ??
          json['video']?.toString() ??
          json['video_url']?.toString() ??
          (aiAnalysisJson is Map
              ? (aiAnalysisJson['videoUrl'] ?? aiAnalysisJson['video'])
                    ?.toString()
              : null),
      thumbnailUrl:
          (mediaJson is Map
              ? resolveThumbnailField(
                  mediaJson['thumbnail'] ?? mediaJson['thumbnailUrl'],
                )
              : null) ??
          resolveThumbnailField(json['thumbnailUrl']) ??
          resolveThumbnailField(json['thumbnail']) ??
          json['imageUrl']?.toString(),
      location: json['location'] is String
          ? json['location']
          : (json['city'] as String? ??
                json['address'] as String? ??
                AppLocale.tr.noLocations),
      rawLocation: json['location'] is Map
          ? Map<String, dynamic>.from(json['location'])
          : null,
      extractedImages:
          (json['extractedImages'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      additionalFields:
          ((json['attributes'] ??
                      json['additionalFields'] ??
                      (json['aiAnalysis'] is Map
                          ? json['aiAnalysis']['additionalFields']
                          : null) ??
                      [])
                  as dynamic)
              is List
          ? ((json['attributes'] ??
                        json['additionalFields'] ??
                        (json['aiAnalysis'] is Map
                            ? json['aiAnalysis']['additionalFields']
                            : null) ??
                        [])
                    as List)
                .map(
                  (e) => e is Map
                      ? {'label': e['label'] ?? e['key'], 'value': e['value']}
                      : e,
                )
                .toList()
          : [],
      status: json['status']?.toString() ?? 'active',
      clickCount: parseInt(json['clickCount']),
      shareCount: parseInt(json['shareCount']),
      chatCount: parseInt(json['chatCount']),
      engagementScore: parseInt(json['engagementScore']),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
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
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return AdUserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '2022-01-01T00:00:00.000Z',
      adsCount: parseInt(
        json['adsCount'] ?? json['ads_count'] ?? json['adCount'],
      ),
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

  final int todayViews;
  final int todayClicks;
  final int todaySaves;
  final int todayChats;
  final dynamic viewsChange;
  final dynamic clicksChange;
  final dynamic savesChange;
  final dynamic chatsChange;
  final dynamic leadsChange;
  final dynamic convRateChange;

  /// 7 values for the weekly views chart.
  final List<double> weeklyViews;

  /// Structured weekly data points.
  final List<AdWeeklyDataModel> weeklyData;

  AdAnalyticsModel({
    required this.totalViews,
    required this.clickCount,
    required this.shareCount,
    required this.chatCount,
    required this.engagementScore,
    required this.totalLeads,
    required this.totalSaves,
    required this.conversionRate,
    this.todayViews = 0,
    this.todayClicks = 0,
    this.todaySaves = 0,
    this.todayChats = 0,
    this.viewsChange = 0,
    this.clicksChange = 0,
    this.savesChange = 0,
    this.chatsChange = 0,
    this.leadsChange = 0,
    this.convRateChange = 0,
    required this.weeklyViews,
    this.weeklyData = const [],
  });

  factory AdAnalyticsModel.fromJson(
    Map<String, dynamic> json, {
    List<AdWeeklyDataModel>? weeklyDataList,
  }) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final List<AdWeeklyDataModel> resolvedWeeklyData = [];
    if (weeklyDataList != null && weeklyDataList.isNotEmpty) {
      resolvedWeeklyData.addAll(weeklyDataList);
    } else {
      final rawWeekly =
          json['weeklyData'] ??
          json['weekly_data'] ??
          json['weeklyViews'] ??
          json['weekly_views'] ??
          json['weekly'] ??
          json['weeklyStats'] ??
          json['weekly_stats'];
      if (rawWeekly is List) {
        for (final item in rawWeekly) {
          resolvedWeeklyData.add(AdWeeklyDataModel.fromDynamic(item));
        }
      }
    }

    final List<double> parsedWeekly = resolvedWeeklyData
        .map<double>((e) => e.views.toDouble())
        .toList();

    return AdAnalyticsModel(
      totalViews: parseInt(
        json['totalViews'] ?? json['viewCount'] ?? json['views'],
      ),
      clickCount: parseInt(json['clickCount'] ?? json['clicks']),
      shareCount: parseInt(json['shareCount'] ?? json['shares']),
      chatCount: parseInt(json['chatCount'] ?? json['chats']),
      engagementScore: parseInt(json['engagementScore']),
      totalLeads: parseInt(json['totalLeads'] ?? json['leads']),
      totalSaves: parseInt(
        json['totalSaves'] ?? json['saveCount'] ?? json['saves'],
      ),
      conversionRate: json['conversionRate']?.toString() ?? '0.0%',
      todayViews: parseInt(json['todayViews']),
      todayClicks: parseInt(json['todayClicks']),
      todaySaves: parseInt(json['todaySaves']),
      todayChats: parseInt(json['todayChats']),
      viewsChange: json['viewsChange'] ?? 0,
      clicksChange: json['clicksChange'] ?? 0,
      savesChange: json['savesChange'] ?? 0,
      chatsChange: json['chatsChange'] ?? 0,
      leadsChange: json['leadsChange'] ?? 0,
      convRateChange: json['convRateChange'] ?? 0,
      weeklyViews: parsedWeekly,
      weeklyData: resolvedWeeklyData,
    );
  }
}
