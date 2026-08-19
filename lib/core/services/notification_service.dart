import 'dart:developer';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/main.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';

// Top level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Stores notification data when app is launched from terminated state.
  // The splash screen should read and consume this after routing to home.
  static Map<String, dynamic>? pendingNotificationData;

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Request permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    log('User granted permission: ${settings.authorizationStatus}');

    // Initialize Local Notifications for foreground
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // For iOS you'd add DarwinInitializationSettings here
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        log('Notification clicked: ${response.payload}');
        if (response.payload != null) {
          try {
            final data = jsonDecode(response.payload!) as Map<String, dynamic>;
            handleNotificationNavigation(data);
          } catch (e) {
            log('Error parsing notification payload: $e');
          }
        }
      },
    );

    // Create channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // name
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // Setup foreground notification presentation options (iOS)
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Register Background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log('Got a message whilst in the foreground!');
      log('Message data: ${message.data}');

      if (message.notification != null) {
        log('Message also contained a notification: ${message.notification}');
        _showLocalNotification(message, channel);
      }
    });

    // Handle background messages that are clicked to open the app
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('A new onMessageOpenedApp event was published!');
      handleNotificationNavigation(message.data);
    });

    // Handle terminating state (app launched from terminated state via notification)
    RemoteMessage? initialMessage = await _firebaseMessaging
        .getInitialMessage();
    if (initialMessage != null) {
      log('App launched from terminated state via notification');
      // Store the data — the SplashScreen will pick this up after routing to home
      pendingNotificationData = initialMessage.data;
    }
  }

  Future<void> handleNotificationNavigation(Map<String, dynamic> data) async {
    log('handleNotificationNavigation: $data');
    final screen = data['screen'];
    final type = data['type'];

    if (type == 'CHAT' && screen == 'ChatScreen') {
      final senderId = data['senderId']?.toString();
      final chatId = data['chatId']?.toString();

      // Try to resolve the other user's name AND adId from the inbox API
      String resolvedName = 'Seller';
      String resolvedAdId = '';
      try {
        final token = TokenManager.instance.getToken() ?? '';
        if (token.isNotEmpty && chatId != null) {
          final response = await http.get(
            Uri.parse('${ApiUrl.getInbox}?filter=all'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          );
          if (response.statusCode == 200) {
            final jsonMap = jsonDecode(response.body);
            if (jsonMap['success'] == true) {
              final dataList = jsonMap['data'] as List<dynamic>? ?? [];
              // Find the room that matches our chatId
              final room = dataList.firstWhere(
                (r) => (r['_id'] ?? '').toString() == chatId,
                orElse: () => null,
              );
              if (room != null) {
                // Extract adId from the room
                final adData = room['adId'];
                resolvedAdId = adData is Map
                    ? adData['_id']?.toString() ?? ''
                    : adData?.toString() ?? '';

                // Figure out which side the current user is on
                final userStr = SharedPref.instance.getUser();
                String currentUserId = '';
                if (userStr != null && userStr.isNotEmpty) {
                  try {
                    final map = jsonDecode(userStr);
                    currentUserId = map['_id'] ?? map['id'] ?? '';
                  } catch (_) {}
                }
                final sData = room['sellerId'] is Map ? room['sellerId'] : {};
                final bData = room['buyerId'] is Map ? room['buyerId'] : {};
                final sellerId = sData['_id']?.toString() ?? '';
                final sellerName = sData['name']?.toString() ?? '';
                final buyerName = bData['name']?.toString() ?? '';
                // If current user is the seller, the other person is the buyer
                if (currentUserId == sellerId) {
                  resolvedName = buyerName.isNotEmpty ? buyerName : 'Seller';
                } else {
                  resolvedName = sellerName.isNotEmpty ? sellerName : 'Seller';
                }
              }
            }
          }
        }
      } catch (e) {
        log('Could not resolve sender name: $e');
      }

      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.push(
          MaterialPageRoute(
            builder: (_) => ConversationScreen(
              adId: resolvedAdId,
              roomId: chatId,
              otherUserId: senderId,
              sellerName: resolvedName,
            ),
          ),
        );
      } else {
        log('navigatorKey.currentState is null');
      }
    }
  }

  void _showLocalNotification(
    RemoteMessage message,
    AndroidNotificationChannel channel,
  ) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      _localNotificationsPlugin.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }
}
