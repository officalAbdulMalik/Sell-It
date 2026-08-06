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

class DeepLinkService {
  // Singleton instance
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  String? _lastProcessedLink;
  GlobalKey<NavigatorState>? _navigatorKey;

  void init(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    _handleInitialUri();
    _handleIncomingUris();
  }

  /// Handle deep link if app was completely closed (terminated)
  Future<void> _handleInitialUri() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        log('DeepLinkService: Received initial uri: $initialUri');
        _processUri(initialUri);
      }
    } catch (e) {
      log('DeepLinkService: Failed to get initial uri: $e');
    }
  }

  /// Handle incoming deep links while app is in background or foreground
  void _handleIncomingUris() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          log('DeepLinkService: Received incoming uri: $uri');
          _processUri(uri);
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

    // Reset duplicate checker after a delay (e.g. 2 seconds)
    // to allow clicking the same link later if desired
    Future.delayed(const Duration(seconds: 2), () {
      if (_lastProcessedLink == uriString) {
        _lastProcessedLink = null;
      }
    });

    final context = _navigatorKey?.currentContext;
    if (context == null) {
      log(
        'DeepLinkService: Navigator context is null. Cannot navigate. Will retry in 1s.',
      );
      // If the app is just starting, the context might not be ready yet.
      Future.delayed(const Duration(seconds: 1), () {
        final retryContext = _navigatorKey?.currentContext;
        if (retryContext != null) {
          _processUriWithContext(uri, retryContext);
        }
      });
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
        (segments[0] == 'cellit.com' || segments[0] == 'www.cellit.com')) {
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FeedAdDetailScreen(id: adId)),
            );
          }
          break;

        case 'chat':
          if (segments.length > 1) {
            final chatId = segments[1];
            // Passing it as adId to ConversationScreen as required by its constructor
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConversationScreen(adId: chatId),
              ),
            );
          }
          break;

        case 'user':
          if (segments.length > 1) {
            final userId = segments[1];
            // Wrapping PublicProfileScreen with BlocProvider and fetching data natively
            Navigator.push(
              context,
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(initialCategory: categoryName),
              ),
            );
          }
          break;

        default:
          log('DeepLinkService: Unsupported deep link action: $action');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unsupported deep link action: $action')),
          );
      }
    } catch (e) {
      log('DeepLinkService: Navigation error: $e');
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
