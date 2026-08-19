class ChatMessageModel {
  final String id;
  final String roomId;
  final String senderId;
  final String? senderName;
  final String message;
  final String? messageType;
  final String? mediaUrl;
  final bool isRead;
  final String createdAt;
  final String updatedAt;
  final bool hasError;
  final double? latitude;
  final double? longitude;

  ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    this.senderName,
    required this.message,
    this.messageType,
    this.mediaUrl,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
    this.hasError = false,
    this.latitude,
    this.longitude,
  });

  ChatMessageModel copyWith({
    String? id,
    String? roomId,
    String? senderId,
    String? senderName,
    String? message,
    String? messageType,
    String? mediaUrl,
    bool? isRead,
    String? createdAt,
    String? updatedAt,
    bool? hasError,
    double? latitude,
    double? longitude,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      message: message ?? this.message,
      messageType: messageType ?? this.messageType,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasError: hasError ?? this.hasError,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final dynamic senderData = json['senderId'] ?? json['sender'];
    final sId = senderData is Map<String, dynamic>
        ? senderData['_id'] ?? senderData['id'] ?? ''
        : senderData?.toString() ?? '';
    final sName = senderData is Map<String, dynamic>
        ? senderData['name'] ?? senderData['username'] ?? senderData['fullName']?.toString()
        : null;

    double? lat;
    double? lng;
    if (json['location'] != null && json['location']['coordinates'] != null) {
      final coords = json['location']['coordinates'];
      if (coords is List && coords.length >= 2) {
        lng = (coords[0] as num).toDouble();
        lat = (coords[1] as num).toDouble();
      }
    }

    return ChatMessageModel(
      id: json['_id'] ?? '',
      roomId: json['roomId'] ?? '',
      senderId: sId,
      senderName: sName,
      message: json['message'] ?? '',
      messageType: json['messageType'],
      mediaUrl: json['mediaUrl'],
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      hasError: json['hasError'] ?? false,
      latitude: lat,
      longitude: lng,
    );
  }

  // To send via socket if needed
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'roomId': roomId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'messageType': messageType,
      'mediaUrl': mediaUrl,
      'isRead': isRead,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'hasError': hasError,
    };
  }
}
