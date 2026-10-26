import 'dart:async';

import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/exception/app_exceptions.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/data/repositories/home_feed_repository.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs [body] with every `http.*` call answered by [status] / [responseBody].
Future<T> _withResponse<T>(
  int status,
  String responseBody,
  Future<T> Function(NetworkApiServices api) body,
) {
  return http.runWithClient(
    () => body(NetworkApiServices()),
    () => MockClient((_) async => http.Response(responseBody, status)),
  );
}

class _FakeFeedRepository extends HomeFeedRepository {
  int calls = 0;

  @override
  Future<HomeFeedResponse> getFeed({String? searchQuery, String? city}) async {
    calls++;
    return const HomeFeedResponse(
      success: true,
      recentlyViewed: [],
      popularProducts: [],
    );
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TokenManager.instance.init();
    NetworkApiServices.onSessionExpired = null;
  });

  group('response handling', () {
    test('204 with empty body is a success', () async {
      final result = await _withResponse(
        204,
        '',
        (api) => api.deleteApiAuthorized('https://x/ads/1', 't'),
      );
      expect(result, {'success': true});
    });

    test('2xx plain-text body is a success', () async {
      final result = await _withResponse(
        200,
        'Deleted',
        (api) => api.getApi('https://x/ok'),
      );
      expect(result['success'], true);
      expect(result['msg'], 'Deleted');
    });

    test('422 throws with the server message instead of "succeeding"', () {
      expect(
        _withResponse(
          422,
          '{"success":false,"message":"Title is required"}',
          (api) => api.postApiWithBody('https://x/ads', {}),
        ),
        throwsA(
          isA<BadRequestException>().having(
            (e) => e.toString(),
            'message',
            contains('Title is required'),
          ),
        ),
      );
    });

    test('404 keeps the server message', () {
      expect(
        _withResponse(
          404,
          '{"message":"Ad not found"}',
          (api) => api.getApi('https://x/ads/9'),
        ),
        throwsA(
          isA<FetchDataException>().having(
            (e) => e.toString(),
            'message',
            contains('Ad not found'),
          ),
        ),
      );
    });

    test('plain-text 401 throws Unauthorized', () {
      expect(
        _withResponse(
          401,
          'Not authorized, token failed',
          (api) => api.getApi('https://x/me'),
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('session expiry', () {
    test('401 on an authorized request fires once per token', () async {
      var fired = 0;
      NetworkApiServices.onSessionExpired = () => fired++;

      for (var i = 0; i < 3; i++) {
        await _withResponse(
          401,
          '{"message":"jwt expired"}',
          (api) => api.getApiAuthorized('https://x/me', 'expired-token-1'),
        ).catchError((_) => null);
      }

      expect(fired, 1);
    });

    test('401 without a token (guest / login) does not log out', () async {
      var fired = 0;
      NetworkApiServices.onSessionExpired = () => fired++;

      await _withResponse(
        401,
        '{"message":"Invalid credentials"}',
        (api) => api.postApiWithBody('https://x/auth/signin', {}),
      ).catchError((_) => null);
      await _withResponse(
        401,
        '{}',
        (api) => api.getApiOptionalAuth('https://x/feed', ''),
      ).catchError((_) => null);

      expect(fired, 0);
    });
  });

  group('home feed refresh', () {
    test('refresh keeps the feed on screen and completes even if unchanged',
        () async {
      final repo = _FakeFeedRepository();
      final bloc = HomeFeedBloc(repository: repo);
      bloc.add(const HomeFeedFetchRequested());
      await bloc.stream.firstWhere((s) => s is HomeFeedLoaded);

      final states = <HomeFeedState>[];
      final sub = bloc.stream.listen(states.add);
      final completer = Completer<void>();
      bloc.add(HomeFeedFetchRequested(completer: completer));

      await completer.future.timeout(const Duration(seconds: 2));
      expect(repo.calls, 2);
      expect(states.whereType<HomeFeedLoading>(), isEmpty);
      expect(bloc.state, isA<HomeFeedLoaded>());

      await sub.cancel();
      await bloc.close();
    });
  });
}
