class ChatBotMessageModel {
  final String id;
  final String role; // "assistant" or "user"
  final String content;
  final DateTime? createdAt;

  ChatBotMessageModel({
    required this.id,
    required this.role,
    required this.content,
    this.createdAt,
  });

  factory ChatBotMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatBotMessageModel(
      id: json['_id'] ?? '',
      role: json['role'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'role': role,
      'content': content,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}
