import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ChatInboxModel {
  final String id;
  final String adId;
  final String suggestedTitle;
  final String category;
  final String price;
  final String adImage;
  final String sellerId;
  final String sellerName;
  final String buyerId;
  final String buyerName;
  final String lastMessage;
  final String lastMessageTime;
  final String createdAt;
  final String updatedAt;
  final dynamic unreadCount;

  ChatInboxModel({
    required this.id,
    required this.adId,
    required this.suggestedTitle,
    required this.category,
    required this.price,
    required this.adImage,
    required this.sellerId,
    required this.sellerName,
    required this.buyerId,
    required this.buyerName,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
    required this.updatedAt,
    this.unreadCount,
  });

  factory ChatInboxModel.fromJson(Map<String, dynamic> json) {
    // Safely extract ad details from various possible key names
    final dynamic rawAd = json['adId'] ?? json['ad'] ?? json['listing'];
    final adData = rawAd is Map<String, dynamic>
        ? rawAd
        : (rawAd is Map
              ? Map<String, dynamic>.from(rawAd)
              : <String, dynamic>{});

    final dynamic rawAi = adData['aiAnalysis'] ?? json['aiAnalysis'];
    final aiAnalysis = rawAi is Map<String, dynamic>
        ? rawAi
        : (rawAi is Map
              ? Map<String, dynamic>.from(rawAi)
              : <String, dynamic>{});

    // ── 1. Title Extraction ───────────────────────────────────────────────────
    String title = '';
    final rawTitle =
        adData['title'] ??
        aiAnalysis['suggestedTitle'] ??
        aiAnalysis['title'] ??
        adData['suggestedTitle'] ??
        json['title'] ??
        json['adTitle'];

    if (rawTitle is Map) {
      title = localizedText(rawTitle);
    } else if (rawTitle != null && rawTitle.toString().trim().isNotEmpty) {
      title = rawTitle.toString().trim();
    }
    if (title.isEmpty || title.toLowerCase() == 'advertisement') {
      final fallback =
          aiAnalysis['suggestedTitle']?.toString() ??
          adData['name']?.toString() ??
          '';
      title = fallback.isNotEmpty ? fallback : AppLocale.tr.itemFallback;
    }

    // ── 2. Category Extraction ────────────────────────────────────────────────
    String category = '';
    final rawCategory =
        adData['category'] ?? aiAnalysis['category'] ?? json['category'];

    if (rawCategory is Map) {
      category =
          rawCategory['name']?.toString() ??
          rawCategory['path']?.toString() ??
          rawCategory['id']?.toString() ??
          '';
    } else if (rawCategory != null) {
      category = rawCategory.toString();
    }
    // Clean category path (e.g. "Electronics & Home Appliances > Computers" -> "Electronics", "Mobiles > Mobile Phones" -> "Mobiles")
    if (category.contains('>')) {
      category = category.split('>').first.trim();
    } else if (category.contains('::')) {
      category = category.split('::').first.trim();
    }
    if (category.contains('&')) {
      category = category.split('&').first.trim();
    }

    // ── 3. Price Extraction ───────────────────────────────────────────────────
    String priceStr = '';
    final rawPrice =
        adData['price'] ??
        aiAnalysis['price'] ??
        aiAnalysis['estimatedMarketPrice'] ??
        adData['estimatedMarketPrice'] ??
        json['price'];

    double? numericPrice;
    if (rawPrice is Map) {
      numericPrice =
          (rawPrice['amount'] as num?)?.toDouble() ??
          (rawPrice['value'] as num?)?.toDouble();
    } else if (rawPrice is num) {
      numericPrice = rawPrice.toDouble();
    } else if (rawPrice != null && rawPrice.toString().isNotEmpty) {
      final cleaned = rawPrice.toString().replaceAll(RegExp(r'[^\d.]'), '');
      numericPrice = double.tryParse(cleaned);
    }

    if (numericPrice != null && numericPrice > 0) {
      // Normal case: valid positive price
      priceStr = formatPrice(numericPrice);
    } else if (numericPrice != null && numericPrice == 0) {
      // Price was parsed successfully but is 0 — show "Rs 0" not a raw Map
      priceStr = 'Rs 0';
    } else if (rawPrice != null &&
        rawPrice is! Map &&
        rawPrice.toString().trim().isNotEmpty) {
      // Only fall back to raw string if it's NOT a Map object
      final s = rawPrice.toString().trim();
      priceStr = s.startsWith('Rs') ? s : 'Rs $s';
    }

    // ── 4. Image Extraction ───────────────────────────────────────────────────
    String adImg = '';
    final dynamic rawMedia = adData['media'] ?? json['media'];
    if (rawMedia is Map) {
      if (rawMedia['thumbnail'] != null &&
          rawMedia['thumbnail'].toString().isNotEmpty) {
        adImg = rawMedia['thumbnail'].toString();
      } else if (rawMedia['thumbnailUrl'] != null &&
          rawMedia['thumbnailUrl'].toString().isNotEmpty) {
        adImg = rawMedia['thumbnailUrl'].toString();
      } else if (rawMedia['image'] != null &&
          rawMedia['image'].toString().isNotEmpty) {
        adImg = rawMedia['image'].toString();
      }
    }

    if (adImg.isEmpty) {
      if (adData['thumbnail'] != null &&
          adData['thumbnail'].toString().isNotEmpty) {
        adImg = adData['thumbnail'].toString();
      } else if (adData['thumbnailUrl'] != null &&
          adData['thumbnailUrl'].toString().isNotEmpty) {
        adImg = adData['thumbnailUrl'].toString();
      } else if (adData['coverImage'] != null &&
          adData['coverImage'].toString().isNotEmpty) {
        adImg = adData['coverImage'].toString();
      } else if (adData['images'] is List &&
          (adData['images'] as List).isNotEmpty) {
        final first = (adData['images'] as List).first;
        adImg = first is Map
            ? (first['url']?.toString() ?? '')
            : first.toString();
      } else if (adData['extractedImages'] is List &&
          (adData['extractedImages'] as List).isNotEmpty) {
        final first = (adData['extractedImages'] as List).first;
        adImg = first is Map
            ? (first['url']?.toString() ?? '')
            : first.toString();
      } else if (aiAnalysis['extractedImages'] is List &&
          (aiAnalysis['extractedImages'] as List).isNotEmpty) {
        final first = (aiAnalysis['extractedImages'] as List).first;
        adImg = first is Map
            ? (first['url']?.toString() ?? '')
            : first.toString();
      } else if (adData['media'] is List &&
          (adData['media'] as List).isNotEmpty) {
        final first = (adData['media'] as List).first;
        adImg = first is Map
            ? (first['url']?.toString() ?? '')
            : first.toString();
      } else if (json['thumbnail'] != null &&
          json['thumbnail'].toString().isNotEmpty) {
        adImg = json['thumbnail'].toString();
      } else if (json['thumbnailUrl'] != null &&
          json['thumbnailUrl'].toString().isNotEmpty) {
        adImg = json['thumbnailUrl'].toString();
      } else if (json['adImage'] != null &&
          json['adImage'].toString().isNotEmpty) {
        adImg = json['adImage'].toString();
      }
    }

    final resolvedImg = ApiUrl.resolveUrl(adImg);

    // ── 5. Seller & Buyer Extraction ──────────────────────────────────────────
    final sData = json['sellerId'] is Map<String, dynamic>
        ? json['sellerId']
        : (json['sellerId'] is Map
              ? Map<String, dynamic>.from(json['sellerId'])
              : <String, dynamic>{});
    final bData = json['buyerId'] is Map<String, dynamic>
        ? json['buyerId']
        : (json['buyerId'] is Map
              ? Map<String, dynamic>.from(json['buyerId'])
              : <String, dynamic>{});

    final sId = sData['_id'] ?? json['sellerId']?.toString() ?? '';
    final sName = sData['name'] ?? sData['fullName'] ?? sData['username'] ?? '';

    final bId = bData['_id'] ?? json['buyerId']?.toString() ?? '';
    final bName = bData['name'] ?? bData['fullName'] ?? bData['username'] ?? '';

    return ChatInboxModel(
      id: json['_id'] ?? json['id'] ?? '',
      adId: adData['_id'] ?? json['adId']?.toString() ?? '',
      suggestedTitle: title,
      category: category,
      price: priceStr,
      adImage: resolvedImg,
      sellerId: sId,
      sellerName: sName,
      buyerId: bId,
      buyerName: bName,
      lastMessage: () {
        final rawMsg = json['lastMessage'] ?? '';
        if (rawMsg is String) {
          if (rawMsg.startsWith('[Offer:')) {
            final content = rawMsg.substring(
              7,
              rawMsg.endsWith(']') ? rawMsg.length - 1 : rawMsg.length,
            );
            final parts = content.split(':');
            return AppLocale.tr.offerRs(parts.isNotEmpty ? parts[0] : '');
          } else if (rawMsg.startsWith('[Audio:')) {
            return AppLocale.tr.voiceNote;
          }
          return rawMsg;
        }
        return '';
      }(),
      lastMessageTime: json['lastMessageTime'] ?? json['updatedAt'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      unreadCount: json['unreadCount'],
    );
  }
}
