import 'dart:convert';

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
    // Safely extract ad details
    final adData = json['adId'] is Map<String, dynamic> ? json['adId'] : {};
    final aiAnalysis = adData['aiAnalysis'] is Map<String, dynamic>
        ? adData['aiAnalysis']
        : {};
    final title = aiAnalysis['suggestedTitle'] ?? 'Advertisement';
    final category = aiAnalysis['category'] ?? '';
    final estimatedPrice = aiAnalysis['estimatedMarketPrice']?.toString() ?? '';

    // Attempt to extract ad image if backend sends it (e.g. thumbnailUrl, extractedImages or images)
    String adImg = '';
    if (adData['thumbnailUrl'] != null && adData['thumbnailUrl'].toString().isNotEmpty) {
      adImg = adData['thumbnailUrl'].toString();
    } else if (adData['extractedImages'] != null &&
        adData['extractedImages'] is List &&
        adData['extractedImages'].isNotEmpty) {
      adImg = adData['extractedImages'][0];
    } else if (adData['images'] != null &&
        adData['images'] is List &&
        adData['images'].isNotEmpty) {
      adImg = adData['images'][0];
    }

    // Extract seller and buyer safely
    final sData = json['sellerId'] is Map<String, dynamic>
        ? json['sellerId']
        : {};
    final bData = json['buyerId'] is Map<String, dynamic>
        ? json['buyerId']
        : {};

    final sId = sData['_id'] ?? json['sellerId']?.toString() ?? '';
    final sName = sData['name'] ?? '';

    final bId = bData['_id'] ?? json['buyerId']?.toString() ?? '';
    final bName = bData['name'] ?? '';

    return ChatInboxModel(
      id: json['_id'] ?? '',
      adId: adData['_id'] ?? json['adId']?.toString() ?? '',
      suggestedTitle: title.toString().isEmpty
          ? 'Advertisement'
          : title.toString(),
      category: category.toString(),
      price: estimatedPrice.isEmpty ? '' : '\Rs $estimatedPrice',
      adImage: adImg,
      sellerId: sId,
      sellerName: sName,
      buyerId: bId,
      buyerName: bName,
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: json['lastMessageTime'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      unreadCount: json['unreadCount'],
    );
  }
}
