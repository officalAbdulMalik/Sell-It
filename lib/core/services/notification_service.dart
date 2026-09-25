import 'dart:convert';
import 'dart:developer';

import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// FIREBASE BACKGROUND MESSAGE HANDLER
// ============================================================

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log(
    'Handling a background message: '
    '${message.messageId}',
  );
}

// ============================================================
// NOTIFICATION SERVICE
// ============================================================

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  // Stores notification data when app is launched from
  // terminated state.
  static Map<String, dynamic>? pendingNotificationData;

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Checks if incoming notification is allowed based on user's notification preferences
  static Future<bool> isNotificationAllowed(RemoteMessage message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStr = prefs.getString('notification_settings_preferences');
      if (savedStr == null || savedStr.isEmpty) {
        return true; // Default: allowed
      }

      final Map<String, dynamic> settings = jsonDecode(savedStr);

      // 1. Master Switch: If Push Notifications is off, suppress ALL notifications
      final bool pushEnabled = settings['Push Notifications'] ?? true;
      if (!pushEnabled) {
        log(
          '🔕 [NotificationService] Push Notifications is turned OFF. Suppressing.',
        );
        return false;
      }

      final data = message.data;
      final type = (data['type'] ?? '').toString().toUpperCase();
      final screen = (data['screen'] ?? '').toString();
      final title = (message.notification?.title ?? data['title'] ?? '')
          .toString()
          .toLowerCase();
      final body = (message.notification?.body ?? data['body'] ?? '')
          .toString()
          .toLowerCase();

      // 2. Messages / Chat
      if (type == 'CHAT' ||
          type == 'MESSAGE' ||
          screen == 'ChatScreen' ||
          type.contains('CHAT') ||
          type.contains('MESSAGE')) {
        final bool msgEnabled = settings['Messages'] ?? true;
        if (!msgEnabled) {
          log(
            '🔕 [NotificationService] Messages notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      // 3. My Ads
      if (type.contains('AD') ||
          type == 'AD_CREATED' ||
          type == 'AD_APPROVED' ||
          type == 'AD_REJECTED' ||
          type == 'AD_VIEWS' ||
          type == 'VIEWS' ||
          type == 'BOOST_AD' ||
          title.contains('ad') ||
          body.contains('ad')) {
        final bool adsEnabled = settings['My Ads'] ?? true;
        if (!adsEnabled) {
          log(
            '🔕 [NotificationService] My Ads notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      // 4. Payments
      if (type.contains('PAYMENT') ||
          type == 'PAYMENT_SUCCESS' ||
          type == 'PAYMENT_FAILED' ||
          type == 'TRANSACTION' ||
          type == 'SUBSCRIPTION' ||
          title.contains('payment') ||
          body.contains('payment')) {
        final bool paymentsEnabled = settings['Payments'] ?? true;
        if (!paymentsEnabled) {
          log(
            '🔕 [NotificationService] Payments notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      // 5. Promotions & Offers
      if (type == 'NEW_OFFER' ||
          type == 'OFFER' ||
          type == 'PROMOTION' ||
          type.contains('PROMO') ||
          type.contains('OFFER') ||
          title.contains('offer') ||
          title.contains('promo') ||
          body.contains('offer') ||
          body.contains('discount')) {
        final bool promoEnabled = settings['Promotions & Offers'] ?? false;
        if (!promoEnabled) {
          log(
            '[NotificationService] Promotions & Offers notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      // 6. Activity
      if (type == 'ACTIVITY' ||
          type == 'ACCOUNT_VERIFIED' ||
          type.contains('ACTIVITY') ||
          title.contains('activity') ||
          title.contains('verified')) {
        final bool activityEnabled = settings['Activity'] ?? false;
        if (!activityEnabled) {
          log(
            '🔕 [NotificationService] Activity notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      // 7. Security Alerts
      if (type == 'SECURITY' ||
          type == 'ALERT' ||
          type.contains('SECURITY') ||
          title.contains('security') ||
          title.contains('password') ||
          title.contains('login alert')) {
        final bool securityEnabled = settings['Security Alerts'] ?? false;
        if (!securityEnabled) {
          log(
            '🔕 [NotificationService] Security Alerts notifications turned OFF. Suppressing.',
          );
          return false;
        }
      }

      return true;
    } catch (e) {
      log('Error checking notification category settings: $e');
      return true;
    }
  }

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> init() async {
    // ----------------------------------------------------------
    // 1. REQUEST FIREBASE NOTIFICATION PERMISSION
    // ----------------------------------------------------------

    final NotificationSettings settings = await _firebaseMessaging
        .requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );

    log(
      'User granted permission: '
      '${settings.authorizationStatus}',
    );

    // ----------------------------------------------------------
    // RETRIEVE & PRINT FCM TOKEN
    // ----------------------------------------------------------
    try {
      final String? fcmToken = await _firebaseMessaging.getToken();
      debugPrint(
        '════════════════════════════════════════════════════════════════',
      );
      debugPrint('🔥 [FCM TOKEN]: $fcmToken');
      debugPrint(
        '════════════════════════════════════════════════════════════════',
      );
      log('FCM Token: $fcmToken');
      // Sync with backend if logged in
      syncFcmToken();
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      debugPrint(
        '════════════════════════════════════════════════════════════════',
      );
      debugPrint('🔥 [FCM TOKEN REFRESHED]: $newToken');
      debugPrint(
        '════════════════════════════════════════════════════════════════',
      );
      log('FCM Token Refreshed: $newToken');
      syncFcmToken();
    });

    // ----------------------------------------------------------
    // 2. INITIALIZATION SETTINGS FOR ANDROID
    // ----------------------------------------------------------

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // ----------------------------------------------------------
    // 3. INITIALIZATION SETTINGS FOR IOS
    // ----------------------------------------------------------

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    // ----------------------------------------------------------
    // 4. INITIALIZATION SETTINGS FOR BOTH PLATFORMS
    // ----------------------------------------------------------

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    // ----------------------------------------------------------
    // 5. INITIALIZE LOCAL NOTIFICATIONS
    // ----------------------------------------------------------

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        log(
          'Notification clicked: '
          '${response.payload}',
        );

        final String? payload = response.payload;

        if (payload != null && payload.isNotEmpty) {
          try {
            final Map<String, dynamic> data =
                jsonDecode(payload) as Map<String, dynamic>;

            handleNotificationNavigation(data);
          } catch (e) {
            log('Error parsing notification payload: $e');
          }
        }
      },
    );

    // ----------------------------------------------------------
    // 6. ANDROID NOTIFICATION CHANNEL
    // ----------------------------------------------------------

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // ----------------------------------------------------------
    // 7. IOS FOREGROUND NOTIFICATION SETTINGS
    // ----------------------------------------------------------

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // ----------------------------------------------------------
    // 8. REGISTER FIREBASE BACKGROUND HANDLER
    // ----------------------------------------------------------

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // ----------------------------------------------------------
    // 9. HANDLE FOREGROUND MESSAGES
    // ----------------------------------------------------------

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('Got a message whilst in the foreground!');

      log('Message data: ${message.data}');

      // Check if category is enabled in Notification Settings
      final isAllowed = await isNotificationAllowed(message);
      if (!isAllowed) {
        log('🔕 Notification suppressed due to user category settings.');
        return;
      }

      if (message.notification != null) {
        log(
          'Message also contained a notification: '
          '${message.notification}',
        );

        _showLocalNotification(message, channel);
      }
    });

    // ----------------------------------------------------------
    // 10. HANDLE NOTIFICATION TAP
    //     WHEN APP IS IN BACKGROUND
    // ----------------------------------------------------------

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('A new onMessageOpenedApp event was published!');

      handleNotificationNavigation(message.data);
    });

    // ----------------------------------------------------------
    // 11. HANDLE NOTIFICATION TAP
    //     WHEN APP WAS TERMINATED
    // ----------------------------------------------------------

    final RemoteMessage? initialMessage = await _firebaseMessaging
        .getInitialMessage();

    if (initialMessage != null) {
      log('App launched from terminated state via notification');

      pendingNotificationData = initialMessage.data;
    }
  }

  // ============================================================
  // SHOW LOCAL NOTIFICATION
  // BOTH ANDROID + IOS
  // ============================================================

  void _showLocalNotification(
    RemoteMessage message,
    AndroidNotificationChannel channel,
  ) {
    final RemoteNotification? notification = message.notification;

    if (notification == null) {
      return;
    }

    _localNotificationsPlugin.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        // ------------------------------------------------------
        // ANDROID
        // ------------------------------------------------------
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.max,
          priority: Priority.high,
        ),

        // ------------------------------------------------------
        // IOS
        // ------------------------------------------------------
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  // ============================================================
  // HANDLE NOTIFICATION NAVIGATION
  // ============================================================

  Future<void> handleNotificationNavigation(Map<String, dynamic> data) async {
    log('handleNotificationNavigation: $data');

    final screen = data['screen'];
    final type = data['type'];

    // ----------------------------------------------------------
    // CHAT NOTIFICATION
    // ----------------------------------------------------------

    if (type == 'CHAT' && screen == 'ChatScreen') {
      final senderId = data['senderId']?.toString();

      final chatId = data['chatId']?.toString();

      // --------------------------------------------------------
      // DEFAULT VALUES
      // --------------------------------------------------------

      String resolvedName =
          (data['sellerName']?.toString().isNotEmpty == true)
              ? data['sellerName'].toString()
              : 'Seller';
      String resolvedAdId = data['adId']?.toString() ?? '';

      // --------------------------------------------------------
      // RESOLVE CHAT INFORMATION (IF MISSING)
      // --------------------------------------------------------

      if (chatId != null && (resolvedAdId.isEmpty || resolvedName == 'Seller')) {
        try {
          final token = TokenManager.instance.getToken() ?? '';

          if (token.isNotEmpty) {
            final response = await http.get(
              Uri.parse('${ApiUrl.getInbox}?filter=all'),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
              },
            ).timeout(const Duration(milliseconds: 800));

            if (response.statusCode == 200) {
              final jsonMap = jsonDecode(response.body);

              if (jsonMap['success'] == true) {
                final dataList = jsonMap['data'] as List<dynamic>? ?? [];

                // ------------------------------------------------
                // FIND ROOM
                // ------------------------------------------------

                dynamic room;

                for (final item in dataList) {
                  if (item is Map && (item['_id'] ?? '').toString() == chatId) {
                    room = item;
                    break;
                  }
                }

                if (room != null) {
                  // ----------------------------------------------
                  // GET AD ID
                  // ----------------------------------------------

                  final adData = room['adId'];

                  if (resolvedAdId.isEmpty) {
                    resolvedAdId = adData is Map
                        ? adData['_id']?.toString() ?? ''
                        : adData?.toString() ?? '';
                  }

                  // ----------------------------------------------
                  // GET CURRENT USER & RESOLVE NAME
                  // ----------------------------------------------

                  if (resolvedName == 'Seller') {
                    final userStr = SharedPref.instance.getUser();

                    String currentUserId = '';

                    if (userStr != null && userStr.isNotEmpty) {
                      try {
                        final map = jsonDecode(userStr);

                        currentUserId = map['_id'] ?? map['id'] ?? '';
                      } catch (_) {}
                    }

                    // ----------------------------------------------
                    // SELLER DATA
                    // ----------------------------------------------

                    final sData = room['sellerId'] is Map
                        ? room['sellerId'] as Map
                        : {};

                    // ----------------------------------------------
                    // BUYER DATA
                    // ----------------------------------------------

                    final bData = room['buyerId'] is Map
                        ? room['buyerId'] as Map
                        : {};

                    final sellerId = sData['_id']?.toString() ?? '';
                    final sName = sData['name']?.toString() ?? '';
                    final buyerName = bData['name']?.toString() ?? '';

                    if (currentUserId == sellerId) {
                      resolvedName = buyerName.isNotEmpty ? buyerName : 'Seller';
                    } else {
                      resolvedName = sName.isNotEmpty ? sName : 'Seller';
                    }
                  }
                }
              }
            }
          }
        } catch (e) {
          log('Could not resolve sender name quickly: $e');
        }
      }

      // --------------------------------------------------------
      // NAVIGATE TO CHAT
      // --------------------------------------------------------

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

  // ============================================================
  // GET & SYNC FCM TOKEN
  // ============================================================

  Future<String?> getFcmToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      return token;
    } catch (e) {
      log('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> syncFcmToken() async {
    try {
      final authToken =
          TokenManager.instance.getToken() ?? SharedPref.instance.getToken();
      if (authToken == null || authToken.isEmpty) {
        log('No auth token found, skipping FCM token sync to backend');
        return;
      }

      final fcmToken = await _firebaseMessaging.getToken();
      if (fcmToken == null || fcmToken.isEmpty) {
        log('FCM token is null, skipping sync');
        return;
      }

      log('Syncing FCM token to backend: $fcmToken');
      final response = await http.post(
        Uri.parse(ApiUrl.userFcmToken),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': fcmToken,
          'fcmToken': fcmToken,
          'deviceToken': fcmToken,
        }),
      );
      log(
        'FCM token backend response: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      log('Error syncing FCM token: $e');
    }
  }
}
