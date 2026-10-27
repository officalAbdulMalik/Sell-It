import 'package:intl/intl.dart';
import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/thumbnail_resolver.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsResponseModel {
  final bool success;
  final MyAdsOverview overview;
  final List<MyAdModel> ads;
  final List<AdWeeklyDataModel> weeklyData;

  MyAdsResponseModel({
    required this.success,
    required this.overview,
    required this.ads,
    this.weeklyData = const [],
  });

  factory MyAdsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawWeekly =
        json['weeklyData'] ?? json['weeklyViews'] ?? json['weekly'];
    final List<AdWeeklyDataModel> parsedWeekly = [];
    if (rawWeekly is List) {
      for (final e in rawWeekly) {
        parsedWeekly.add(AdWeeklyDataModel.fromDynamic(e));
      }
    }

    return MyAdsResponseModel(
      success:
          json['success'] == true ||
          json['success']?.toString().toLowerCase() == 'true' ||
          json['status'] == true ||
          json['status']?.toString().toLowerCase() == 'success' ||
          json['ads'] != null,
      overview: MyAdsOverview.fromJson(json['overview'] ?? {}),
      ads:
          (json['ads'] as List?)
              ?.map(
                (e) => MyAdModel.fromJson(
                  e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
      weeklyData: parsedWeekly,
    );
  }
}

class AdWeeklyDataModel {
  final String date;
  final String day;
  final int views;
  final int clicks;
  final int saves;
  final int chats;

  const AdWeeklyDataModel({
    this.date = '',
    this.day = '',
    this.views = 0,
    this.clicks = 0,
    this.saves = 0,
    this.chats = 0,
  });

  factory AdWeeklyDataModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final dateStr = json['date']?.toString() ?? '';
    String dayStr = json['day']?.toString() ?? '';
    if (dayStr.isEmpty && dateStr.isNotEmpty) {
      try {
        final parsed = DateTime.parse(dateStr);
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        dayStr = days[parsed.weekday - 1];
      } catch (_) {}
    }

    return AdWeeklyDataModel(
      date: dateStr,
      day: dayStr,
      views: parseInt(
        json['views'] ??
            json['viewCount'] ??
            json['view'] ??
            json['viewsCount'] ??
            json['view_count'] ??
            json['views_count'],
      ),
      clicks: parseInt(
        json['clicks'] ??
            json['clickCount'] ??
            json['click'] ??
            json['clicksCount'] ??
            json['click_count'] ??
            json['clicks_count'],
      ),
      saves: parseInt(
        json['saves'] ??
            json['saveCount'] ??
            json['save'] ??
            json['savesCount'] ??
            json['save_count'] ??
            json['saves_count'] ??
            json['likes'],
      ),
      chats: parseInt(
        json['chats'] ??
            json['chatCount'] ??
            json['chat'] ??
            json['chatsCount'] ??
            json['chat_count'] ??
            json['chats_count'] ??
            json['comments'],
      ),
    );
  }

  factory AdWeeklyDataModel.fromDynamic(dynamic item) {
    if (item is Map) {
      return AdWeeklyDataModel.fromJson(Map<String, dynamic>.from(item));
    } else if (item is num) {
      return AdWeeklyDataModel(views: item.toInt());
    } else if (item != null) {
      final parsed = int.tryParse(item.toString());
      if (parsed != null) {
        return AdWeeklyDataModel(views: parsed);
      }
    }
    return const AdWeeklyDataModel();
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'day': day,
      'views': views,
      'clicks': clicks,
      'saves': saves,
      'chats': chats,
    };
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
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return MyAdsOverview(
      totalViews: parseInt(
        json['totalViews'] ?? json['viewCount'] ?? json['views'],
      ),
      totalClicks: parseInt(
        json['totalClicks'] ?? json['clickCount'] ?? json['clicks'],
      ),
      totalSaves: parseInt(
        json['totalSaves'] ?? json['saveCount'] ?? json['saves'],
      ),
      totalChats: parseInt(
        json['totalChats'] ?? json['chatCount'] ?? json['chats'],
      ),
      totalLeads: parseInt(
        json['totalLeads'] ?? json['leadCount'] ?? json['leads'],
      ),
      conversionRate: json['conversionRate']?.toString() ?? '0%',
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

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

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
          ? parseDouble(priceJson['amount'])
          : parseDouble(json['estimatedMarketPrice']),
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
        aiAnalysisJson is Map
            ? Map<String, dynamic>.from(aiAnalysisJson)
            : json,
      ),
      id:
          json['_id']?.toString() ??
          json['id']?.toString() ??
          json['adId']?.toString() ??
          '',
      // The listing schema nests this as {_id, name}; the old shape was a
      // plain string id.
      userId: userIdJson is Map
          ? (userIdJson['_id']?.toString() ?? '')
          : userIdJson?.toString() ?? '',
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
          : AppLocale.tr.noTitle,
      price: formatPrice(aiAnalysis.estimatedMarketPrice),
      location: city.isNotEmpty
          ? city
          : (address.isNotEmpty ? address : AppLocale.tr.noLocations),
      date: formattedDate,
      category: aiAnalysis.category.isNotEmpty
          ? aiAnalysis.category
          : AppLocale.tr.uncategorized,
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
