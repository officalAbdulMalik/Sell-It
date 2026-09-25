import 'package:flutter/material.dart';

import 'package:cell_it/configs/app_images/app_images.dart';

enum NotificationIconType { text, icon, image }

class NotificationModel {
  final String id;
  final String type;        // e.g. 'CHAT', 'OFFER'
  final String? senderId;   // used for CHAT routing
  final String? chatId;     // used for CHAT routing
  final String? adId;       // used for CHAT/AD routing
  final NotificationIconType iconType;
  final String? iconText;
  final IconData? iconData;
  final String? imagePath;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final DateTime createdAt;
  final bool isUnread;

  NotificationModel({
    required this.id,
    required this.type,
    this.senderId,
    this.chatId,
    this.adId,
    required this.iconType,
    this.iconText,
    this.iconData,
    this.imagePath,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.isUnread = true,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final String type = json['type']?.toString().toUpperCase() ?? '';
    final String title = json['title']?.toString() ?? 'Notification';
    // Extract routing data — backend uses 'dataPayload' key
    final String? senderId = json['dataPayload']?['senderId']?.toString() ?? json['senderId']?.toString();
    final String? chatId = json['dataPayload']?['chatId']?.toString() ?? json['chatId']?.toString();
    final String? adId = json['dataPayload']?['adId']?.toString() ??
        json['dataPayload']?['ad']?.toString() ??
        json['adId']?.toString();
    
    // Default fallback values
    NotificationIconType iconType = NotificationIconType.image;
    IconData? iconData;
    String? iconText;
    String? imagePath = AppImages.notificationIcon;
    Color iconColor = const Color(0xFF3B82F6);
    Color iconBgColor = const Color(0xFFEFF6FF);

    String getInitials(String text) {
      if (text.isEmpty) return '';
      List<String> words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      if (words.length >= 2) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      } else if (words.length == 1) {
        return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
      }
      return '';
    }

    if (type == 'MESSAGE' || type == 'CHAT') {
      iconType = NotificationIconType.text;
      iconText = getInitials(title);
      iconColor = const Color(0xFF3B82F6); // Blue
      iconBgColor = const Color(0xFFEFF6FF);
    } else if (type == 'AD_CREATED' || type == 'AD_APPROVED' || title.toLowerCase().contains('approved')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.checked;
      iconColor = const Color(0xFF10B981); // Green
      iconBgColor = const Color(0xFFECFDF5);
    } else if (type == 'NEW_OFFER' || type == 'OFFER' || title.toLowerCase().contains('offer')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.leads;
      iconColor = const Color(0xFF10B981); // Green
      iconBgColor = const Color(0xFFECFDF5);
    } else if (type == 'AD_VIEWS' || type == 'VIEWS' || title.toLowerCase().contains('view')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.view;
      iconColor = const Color(0xFFA855F7); // Purple
      iconBgColor = const Color(0xFFFAF5FF);
    } else if (type == 'PRICE_DROP' || title.toLowerCase().contains('price drop')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.rate;
      iconColor = const Color(0xFFF97316); // Orange
      iconBgColor = const Color(0xFFFFF7ED);
    } else if (type == 'BOOST_AD' || title.toLowerCase().contains('boost')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.boster;
      iconColor = const Color(0xFFEAB308); // Yellow
      iconBgColor = const Color(0xFFFEFCE8);
    } else if (type == 'ACCOUNT_VERIFIED' || title.toLowerCase().contains('verified')) {
      iconType = NotificationIconType.image;
      imagePath = AppImages.verified;
      iconColor = const Color(0xFF64748B); // Slate
      iconBgColor = const Color(0xFFF8FAFC);
    } else {
      // Fallback for unknown: try to guess if it's a person's name
      if (title.split(' ').length <= 2 && !title.toLowerCase().contains('ad') && !title.toLowerCase().contains('alert')) {
        iconType = NotificationIconType.text;
        iconText = getInitials(title);
        iconColor = const Color(0xFF3B82F6);
        iconBgColor = const Color(0xFFEFF6FF);
      } else {
        iconType = NotificationIconType.image;
        imagePath = AppImages.notificationIcon;
        iconColor = const Color(0xFF64748B);
        iconBgColor = const Color(0xFFF8FAFC);
      }
    }

    return NotificationModel(
      id: json['_id']?.toString() ?? '',
      type: type,
      senderId: senderId,
      chatId: chatId,
      adId: adId,
      iconType: iconType,
      iconText: iconText,
      iconData: iconData,
      imagePath: imagePath,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      title: title,
      subtitle: json['body']?.toString() ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString()) 
          : DateTime.now(),
      isUnread: !(json['isRead'] == true),
    );
  }

  NotificationModel copyWith({
    String? id,
    String? type,
    String? senderId,
    String? chatId,
    String? adId,
    NotificationIconType? iconType,
    String? iconText,
    IconData? iconData,
    String? imagePath,
    Color? iconColor,
    Color? iconBgColor,
    String? title,
    String? subtitle,
    DateTime? createdAt,
    bool? isUnread,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      senderId: senderId ?? this.senderId,
      chatId: chatId ?? this.chatId,
      adId: adId ?? this.adId,
      iconType: iconType ?? this.iconType,
      iconText: iconText ?? this.iconText,
      iconData: iconData ?? this.iconData,
      imagePath: imagePath ?? this.imagePath,
      iconColor: iconColor ?? this.iconColor,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      createdAt: createdAt ?? this.createdAt,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
