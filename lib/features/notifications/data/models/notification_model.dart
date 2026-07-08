import 'package:flutter/material.dart';

enum NotificationIconType { text, icon }

class NotificationModel {
  final String id;
  final NotificationIconType iconType;
  final String? iconText;
  final IconData? iconData;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final DateTime createdAt;
  final bool isUnread;

  NotificationModel({
    required this.id,
    required this.iconType,
    this.iconText,
    this.iconData,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.isUnread = true,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final String type = json['type']?.toString() ?? '';
    
    // Default fallback values
    NotificationIconType iconType = NotificationIconType.icon;
    IconData? iconData = Icons.notifications_none;
    String? iconText;
    Color iconColor = const Color(0xFF3B82F6);
    Color iconBgColor = const Color(0xFFEFF6FF);

    if (type == 'AD_CREATED') {
      iconType = NotificationIconType.icon;
      iconData = Icons.check_circle_outline_rounded;
      iconColor = const Color(0xFF10B981); // Green
      iconBgColor = const Color(0xFFECFDF5);
    } else if (type == 'MESSAGE') {
      iconType = NotificationIconType.icon;
      iconData = Icons.message_outlined;
      iconColor = const Color(0xFF3B82F6); // Blue
      iconBgColor = const Color(0xFFEFF6FF);
    } else {
      // Fallback for unknown
      iconType = NotificationIconType.icon;
      iconData = Icons.notifications_active_outlined;
      iconColor = const Color(0xFFA855F7); // Purple
      iconBgColor = const Color(0xFFFAF5FF);
    }

    return NotificationModel(
      id: json['_id']?.toString() ?? '',
      iconType: iconType,
      iconText: iconText,
      iconData: iconData,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      title: json['title']?.toString() ?? 'Notification',
      subtitle: json['body']?.toString() ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString()) 
          : DateTime.now(),
      isUnread: !(json['isRead'] == true),
    );
  }

  NotificationModel copyWith({
    String? id,
    NotificationIconType? iconType,
    String? iconText,
    IconData? iconData,
    Color? iconColor,
    Color? iconBgColor,
    String? title,
    String? subtitle,
    DateTime? createdAt,
    bool? isUnread,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      iconType: iconType ?? this.iconType,
      iconText: iconText ?? this.iconText,
      iconData: iconData ?? this.iconData,
      iconColor: iconColor ?? this.iconColor,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      createdAt: createdAt ?? this.createdAt,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
