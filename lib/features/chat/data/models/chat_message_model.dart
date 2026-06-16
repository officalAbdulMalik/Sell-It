class ChatMessageModel {
  final String id;
  final String roomId;
  final String senderId;
  final String message;
  final bool isRead;
  final String createdAt;
  final String updatedAt;

  ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final dynamic senderData = json['senderId'] ?? json['sender'];
    final sId = senderData is Map<String, dynamic>
        ? senderData['_id'] ?? senderData['id'] ?? ''
        : senderData?.toString() ?? '';

    return ChatMessageModel(
      id: json['_id'] ?? '',
      roomId: json['roomId'] ?? '',
      senderId: sId,
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  // To send via socket if needed
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'roomId': roomId,
      'senderId': senderId,
      'message': message,
      'isRead': isRead,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
