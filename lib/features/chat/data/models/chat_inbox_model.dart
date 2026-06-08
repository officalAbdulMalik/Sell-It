class ChatInboxModel {
  final String id;
  final String adId;
  final String suggestedTitle;
  final String sellerId;
  final String buyerId;
  final String lastMessage;
  final String lastMessageTime;
  final String createdAt;
  final String updatedAt;

  ChatInboxModel({
    required this.id,
    required this.adId,
    required this.suggestedTitle,
    required this.sellerId,
    required this.buyerId,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatInboxModel.fromJson(Map<String, dynamic> json) {
    // Safely extract ad details
    final adData = json['adId'] is Map<String, dynamic> ? json['adId'] : {};
    final aiAnalysis = adData['aiAnalysis'] is Map<String, dynamic> ? adData['aiAnalysis'] : {};
    final title = aiAnalysis['suggestedTitle'] ?? 'Advertisement';

    // Extract seller and buyer IDs safely
    final sId = json['sellerId'] is Map<String, dynamic> 
        ? json['sellerId']['_id'] ?? ''
        : json['sellerId']?.toString() ?? '';
    
    final bId = json['buyerId'] is Map<String, dynamic>
        ? json['buyerId']['_id'] ?? ''
        : json['buyerId']?.toString() ?? '';

    return ChatInboxModel(
      id: json['_id'] ?? '',
      adId: adData['_id'] ?? json['adId']?.toString() ?? '',
      suggestedTitle: title.toString().isEmpty ? 'Advertisement' : title.toString(),
      sellerId: sId,
      buyerId: bId,
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: json['lastMessageTime'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
