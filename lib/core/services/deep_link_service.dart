import 'dart:async';
import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/core/localization/app_locale.dart';

class DeepLinkService {
  // Singleton instance
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  String? _lastProcessedLink;
  GlobalKey<NavigatorState>? _navigatorKey;

  /// Tracks whether the app has finished splash and loaded the main navigation screen.
  /// When false (cold start / splash active), deep links are stored in [pendingUri].
  /// When true (warm start / app active), deep links are navigated immediately.
  static bool isAppReady = false;

  /// Stores a deep link URI received during cold start (before splash finishes).
  /// MainNavigationScreen consumes this after it is fully rendered.
  static Uri? pendingUri;

  void init(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    _handleInitialUri();
    _handleIncomingUris();
  }

  /// Handle deep link if app was completely closed (cold start / terminated)
  Future<void> _handleInitialUri() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        log(
          'DeepLinkService: Received initial uri: $initialUri (isAppReady: $isAppReady)',
        );
        if (!isAppReady) {
          pendingUri = initialUri;
        } else {
          _processUri(initialUri);
        }
      }
    } catch (e) {
      log('DeepLinkService: Failed to get initial uri: $e');
    }
  }

  /// Handle incoming deep links while app is in background or foreground (warm start)
  void _handleIncomingUris() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          log(
            'DeepLinkService: Received incoming uri: $uri (isAppReady: $isAppReady)',
          );
          if (!isAppReady) {
            // App is still on splash screen. Queue URI for MainNavigationScreen.
            pendingUri = uri;
          } else {
            // App is running. Navigate immediately.
            _processUri(uri);
          }
        }
      },
      onError: (err) {
        log('DeepLinkService: Error processing stream uri: $err');
      },
    );
  }

  /// Parse and navigate based on the URI
  void _processUri(Uri uri) {
    // Prevent duplicate processing of the same URI immediately
    final uriString = uri.toString();
    if (_lastProcessedLink == uriString) {
      log('DeepLinkService: Duplicate URI detected, skipping: $uriString');
      return;
    }
    _lastProcessedLink = uriString;

    // Reset duplicate checker after 1.5 seconds so user can click the link again if they want
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_lastProcessedLink == uriString) {
        _lastProcessedLink = null;
      }
    });

    final context = _navigatorKey?.currentContext;
    if (context == null) {
      log(
        'DeepLinkService: Navigator context is null. Storing pendingUri: $uri',
      );
      pendingUri = uri;
      return;
    }

    _processUriWithContext(uri, context);
  }

  void _processUriWithContext(Uri uri, BuildContext context) {
    // For custom schemes (cellit://ad/123), the host is 'ad' and path is '/123'
    // For App Links (https://cellit.com/ad/123), the host is 'cellit.com' and path is '/ad/123'

    // We combine host and path segments to have a unified structure
    List<String> segments = [];
    if (uri.host.isNotEmpty) {
      segments.add(uri.host);
    }
    segments.addAll(uri.pathSegments);

    // If future migration to App Links uses cellit.com, we just ignore the domain segment
    if (segments.isNotEmpty &&
        (segments[0] == 'cellit.com' ||
            segments[0] == 'www.cellit.com' ||
            segments[0] == 'shy-discipline-780292.framer.app' ||
            segments[0] == 'cell-it-7ba63.web.app')) {
      segments.removeAt(0);
    }

    if (segments.isEmpty) {
      log('DeepLinkService: No path segments in URI: $uri');
      return;
    }

    final action = segments[0];
    log('DeepLinkService: Action - $action');

    try {
      switch (action) {
        case 'ad':
          if (segments.length > 1) {
            final adId = segments[1];
            // FeedAdDetailScreen handles its own API fetching (FeedAdFetchRequested) in initState
            // rootNavigator: true ensures we push over PersistentTabView's nested navigator
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(builder: (_) => FeedAdDetailScreen(id: adId)),
            );
          }
          break;

        case 'chat':
          if (segments.length > 1) {
            final chatId = segments[1];
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => ConversationScreen(adId: chatId),
              ),
            );
          }
          break;

        case 'user':
          if (segments.length > 1) {
            final userId = segments[1];
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (context) =>
                      di.sl<PublicProfileBloc>()
                        ..add(FetchPublicProfileEvent(userId)),
                  child: const PublicProfileScreen(),
                ),
              ),
            );
          }
          break;

        case 'category':
          if (segments.length > 1) {
            final categoryName = segments[1];
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => SearchScreen(initialCategory: categoryName),
              ),
            );
          }
          break;

        default:
          log('DeepLinkService: Unsupported deep link action: $action');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.unsupportedDeepLink('$action')),
            ),
          );
      }
    } catch (e) {
      log('DeepLinkService: Navigation error: $e');
    }
  }

  /// Called by SplashScreen after navigating to home, to process a cold-start deep link.
  void processPendingUri(Uri uri) {
    final context = _navigatorKey?.currentContext;
    if (context != null) {
      _processUriWithContext(uri, context);
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
