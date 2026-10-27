import 'package:flutter/material.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ChatUtils {
  static String getUserInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  static Color getAvatarColor(String name) {
    const colors = [
      Color(0xFF8B5CF6), // Purple
      Color(0xFF3B82F6), // Blue
      Color(0xFF10B981), // Green
      Color(0xFFF59E0B), // Orange
      Color(0xFFEC4899), // Pink
      Color(0xFF6366F1), // Indigo
      Color(0xFF14B8A6), // Teal
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (prev, elem) => prev + elem);
    return colors[hash % colors.length];
  }

  static String formatDate(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inSeconds < 60) {
        return AppLocale.tr.chatTimeNow;
      } else if (difference.inMinutes < 60) {
        return AppLocale.tr.chatTimeMinutes(difference.inMinutes);
      } else if (now.day == date.day &&
          now.month == date.month &&
          now.year == date.year) {
        return AppLocale.tr.chatTimeHours(difference.inHours);
      } else {
        final yesterday = DateTime(now.year, now.month, now.day - 1);
        final targetDate = DateTime(date.year, date.month, date.day);

        if (targetDate == yesterday) {
          return AppLocale.tr.yesterday;
        } else {
          final days = difference.inDays;
          if (days > 0 && days < 7) {
            return AppLocale.tr.chatTimeDays(days);
          } else {
            return '${date.day}/${date.month}/${date.year}';
          }
        }
      }
    } catch (e) {
      return '';
    }
  }

  static int getParsedUnread(
    dynamic inbox,
    String myUserId,
    bool isSelling,
    Map<String, int> liveUnreadCounts,
  ) {
    int parsed = 0;
    final dynamic rawUnread = inbox.unreadCount;
    if (rawUnread != null) {
      if (rawUnread is int) {
        parsed = rawUnread;
      } else if (rawUnread is Map) {
        if (rawUnread.containsKey(myUserId)) {
          parsed = int.tryParse(rawUnread[myUserId].toString()) ?? 0;
        } else {
          final roleKey = isSelling ? 'seller' : 'buyer';
          if (rawUnread.containsKey(roleKey)) {
            parsed = int.tryParse(rawUnread[roleKey].toString()) ?? 0;
          }
        }
      } else {
        parsed = int.tryParse(rawUnread.toString()) ?? 0;
      }
    }
    return parsed + (liveUnreadCounts[inbox.id] ?? 0);
  }
}
