import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/thumbnail_resolver.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdMedia {
  final String video;
  final String thumbnail;

  MyAdMedia({this.video = '', this.thumbnail = ''});

  factory MyAdMedia.fromJson(dynamic json) {
    if (json is Map) {
      return MyAdMedia(
        video: (json['video'] ?? json['videoUrl'])?.toString() ?? '',
        thumbnail:
            resolveThumbnailField(
              json['thumbnail'] ?? json['thumbnailUrl'] ?? json['image'],
            ) ??
            '',
      );
    }
    return MyAdMedia();
  }
}

class MyAdModel {
  final String id;
  final String title;
  final String price;
  final String location;
  final String date;
  final String category;
  final String adNumber;
  final MyAdMedia media;
  final String status; // 'active', 'pending', 'rejected', 'inactive'
  final String? badge; // 'featured', 'trending', null
  final String? rejectionTitle; // e.g. 'Policy Violation', 'Missing Images'
  final String? rejectionReason; // shown for rejected ads
  final String? condition;
  final String description;
  final String city;
  final String address;
  final String flow;
  final int views;
  final int likes;
  final int comments;
  final int shares;
  final int clickCount;
  final int engagementScore;
  final List<dynamic> attributes;
  final List<dynamic> additionalItems;
  final List<String> extractedImages;

  // Direct getters for backward compatibility
  String get imageUrl => media.thumbnail.isNotEmpty
      ? media.thumbnail
      : (extractedImages.isNotEmpty ? extractedImages.first : '');
  String? get videoUrl => media.video.isNotEmpty ? media.video : null;
  String? get thumbnailUrl =>
      media.thumbnail.isNotEmpty ? media.thumbnail : null;

  MyAdModel({
    required this.id,
    required this.title,
    required this.price,
    required this.location,
    required this.date,
    required this.category,
    required this.adNumber,
    required this.media,
    required this.status,
    this.badge,
    this.condition,
    this.rejectionTitle,
    this.rejectionReason,
    this.description = '',
    this.city = '',
    this.address = '',
    this.flow = 'goods',
    this.views = 0,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.clickCount = 0,
    this.engagementScore = 0,
    this.attributes = const [],
    this.additionalItems = const [],
    this.extractedImages = const [],
  });

  MyAdModel copyWith({
    String? id,
    String? title,
    String? price,
    String? location,
    String? date,
    String? category,
    String? adNumber,
    MyAdMedia? media,
    String? status,
    String? badge,
    String? condition,
    String? rejectionTitle,
    String? rejectionReason,
    String? description,
    String? city,
    String? address,
    String? flow,
    int? views,
    int? likes,
    int? comments,
    int? shares,
    int? clickCount,
    int? engagementScore,
    List<dynamic>? attributes,
    List<dynamic>? additionalItems,
    List<String>? extractedImages,
  }) {
    return MyAdModel(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      location: location ?? this.location,
      date: date ?? this.date,
      category: category ?? this.category,
      adNumber: adNumber ?? this.adNumber,
      media: media ?? this.media,
      status: status ?? this.status,
      badge: badge ?? this.badge,
      condition: condition ?? this.condition,
      rejectionTitle: rejectionTitle ?? this.rejectionTitle,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      description: description ?? this.description,
      city: city ?? this.city,
      address: address ?? this.address,
      flow: flow ?? this.flow,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      clickCount: clickCount ?? this.clickCount,
      engagementScore: engagementScore ?? this.engagementScore,
      attributes: attributes ?? this.attributes,
      additionalItems: additionalItems ?? this.additionalItems,
      extractedImages: extractedImages ?? this.extractedImages,
    );
  }

  factory MyAdModel.fromJson(Map<String, dynamic> json) {
    final mediaJson = json['media'];
    final aiAnalysisJson = json['aiAnalysis'];

    // ── 1. Title Extraction (Handle {en, ur} map or string) ───────────────────
    String parsedTitle = AppLocale.tr.noTitle;
    final rawTitle =
        json['title'] ??
        (aiAnalysisJson is Map
            ? aiAnalysisJson['suggestedTitle'] ?? aiAnalysisJson['title']
            : null);
    if (rawTitle is Map) {
      parsedTitle = localizedText(rawTitle);
    } else if (rawTitle != null && rawTitle.toString().trim().isNotEmpty) {
      parsedTitle = rawTitle.toString().trim();
    }

    // ── 2. Price Extraction (Handle {amount, currency} map or numeric/string) ──
    String parsedPrice = 'N/A';
    final rawPrice =
        json['price'] ??
        (aiAnalysisJson is Map
            ? aiAnalysisJson['price'] ?? aiAnalysisJson['estimatedMarketPrice']
            : null);
    if (rawPrice is Map) {
      final amount = rawPrice['amount'] ?? rawPrice['value'];
      if (amount is num) {
        parsedPrice = formatPrice(amount.toDouble());
      } else if (amount != null) {
        final parsed = double.tryParse(amount.toString());
        parsedPrice = parsed != null ? formatPrice(parsed) : amount.toString();
      }
    } else if (rawPrice is num) {
      parsedPrice = formatPrice(rawPrice.toDouble());
    } else if (rawPrice != null && rawPrice.toString().isNotEmpty) {
      parsedPrice = rawPrice.toString();
    }

    // ── 3. Category Extraction (Handle {path, id} map or string) ──────────────
    String parsedCategory = AppLocale.tr.uncategorized;
    final rawCategory =
        json['category'] ??
        (aiAnalysisJson is Map ? aiAnalysisJson['category'] : null);
    if (rawCategory is Map) {
      parsedCategory =
          rawCategory['path']?.toString() ??
          rawCategory['id']?.toString() ??
          rawCategory['name']?.toString() ??
          AppLocale.tr.uncategorized;
    } else if (rawCategory != null && rawCategory.toString().isNotEmpty) {
      parsedCategory = rawCategory.toString();
    }

    // ── 4. Location & Address Extraction ──────────────────────────────────────
    final city = json['city']?.toString() ?? '';
    final address = json['address']?.toString() ?? '';
    final rawLoc = json['location'];
    String locString = '';
    if (city.isNotEmpty) {
      locString = city;
    } else if (address.isNotEmpty) {
      locString = address;
    } else if (rawLoc is String && rawLoc.isNotEmpty) {
      locString = rawLoc;
    } else {
      locString = AppLocale.tr.noLocationShort;
    }

    // ── 5. Date formatting ───────────────────────────────────────────────────
    String formattedDate = json['date']?.toString() ?? '';
    if (formattedDate.isEmpty) {
      final created = json['createdAt']?.toString() ?? '';
      if (created.isNotEmpty) {
        try {
          formattedDate = DateFormat('MMM d').format(DateTime.parse(created));
        } catch (_) {}
      }
    }

    // ── 6. Media Extraction (video & thumbnail) ──────────────────────────────
    final parsedMedia = MyAdMedia(
      video:
          (mediaJson is Map
                  ? (mediaJson['video'] ?? mediaJson['videoUrl'])
                  : json['videoUrl'] ?? json['video'] ?? json['video_url'])
              ?.toString() ??
          (aiAnalysisJson is Map
              ? (aiAnalysisJson['videoUrl'] ?? aiAnalysisJson['video'])
                    ?.toString()
              : '') ??
          '',
      thumbnail:
          (mediaJson is Map
                  ? (mediaJson['thumbnail'] ??
                        mediaJson['thumbnailUrl'] ??
                        mediaJson['image'])
                  : json['thumbnailUrl'] ??
                        json['thumbnail'] ??
                        json['imageUrl'])
              ?.toString() ??
          '',
    );

    final id =
        json['_id']?.toString() ??
        json['id']?.toString() ??
        json['adId']?.toString() ??
        '';

    // ── 7. Description Extraction ─────────────────────────────────────────────
    String desc = '';
    final rawDesc =
        json['description'] ??
        (aiAnalysisJson is Map ? aiAnalysisJson['description'] : null);
    if (rawDesc is Map) {
      desc = localizedText(rawDesc);
    } else if (rawDesc != null) {
      desc = rawDesc.toString();
    }

    // ── 8. Extracted Images ──────────────────────────────────────────────────
    List<String> images = [];
    if (json['extractedImages'] is List) {
      images = (json['extractedImages'] as List)
          .map((e) => e.toString())
          .toList();
    } else if (mediaJson is Map && mediaJson['images'] is List) {
      images = (mediaJson['images'] as List).map((e) => e.toString()).toList();
    }

    return MyAdModel(
      id: id,
      title: parsedTitle,
      price: parsedPrice,
      location: locString,
      date: formattedDate,
      category: parsedCategory,
      adNumber: id.length > 5 ? '#${id.substring(id.length - 5)}' : '#$id',
      media: parsedMedia,
      status: json['status']?.toString() ?? 'active',
      badge: json['badge']?.toString(),
      condition:
          json['condition']?.toString() ??
          (aiAnalysisJson is Map
              ? aiAnalysisJson['detectedCondition']?.toString()
              : null),
      rejectionTitle: json['rejectionTitle']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      description: desc,
      city: city,
      address: address,
      flow: json['flow']?.toString() ?? 'goods',
      views: json['viewCount'] ?? json['views'] ?? 0,
      likes: json['saveCount'] ?? json['likes'] ?? 0,
      comments: json['chatCount'] ?? json['comments'] ?? 0,
      shares: json['shareCount'] ?? json['shares'] ?? 0,
      clickCount: json['clickCount'] ?? 0,
      engagementScore: json['engagementScore'] ?? 0,
      attributes:
          (json['attributes'] as List?) ??
          (json['additionalFields'] as List?) ??
          const [],
      additionalItems: (json['additionalItems'] as List?) ?? const [],
      extractedImages: images,
    );
  }
}
