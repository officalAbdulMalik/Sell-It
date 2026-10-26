import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/socket_payload.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_state.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_state.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_event.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

MyAdsResponseModel _response(List<Map<String, dynamic>> ads) =>
    MyAdsResponseModel.fromJson({'success': true, 'ads': ads});

class _FakeMyAdsRepository extends MyAdsRepository {
  _FakeMyAdsRepository({required this.actionResult, this.throwOnAction = false});

  final dynamic actionResult;
  final bool throwOnAction;
  MyAdsResponseModel serverAds = _response([
    {'_id': 'a1', 'status': 'active'},
    {'_id': 'a2', 'status': 'active'},
  ]);

  @override
  Future<MyAdsResponseModel> fetchMyAds() async => serverAds;

  Future<dynamic> _action() async {
    if (throwOnAction) throw Exception('network down');
    return actionResult;
  }

  @override
  Future<dynamic> deleteAd(String adId) => _action();

  @override
  Future<dynamic> markAdSold(String adId) => _action();
}

class _CountingMyAdsRepository extends MyAdsRepository {
  int fetches = 0;
  bool failNext = false;

  @override
  Future<MyAdsResponseModel> fetchMyAds() async {
    fetches++;
    if (failNext) {
      failNext = false;
      throw Exception('No authorization token');
    }
    return _response([{'_id': 'a1', 'status': 'active'}]);
  }
}

Future<List<MyAdsState>> _run(MyAdsBloc bloc, MyAdsEvent event) async {
  final states = <MyAdsState>[];
  final sub = bloc.stream.listen(states.add);
  bloc.add(event);
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  return states;
}

Future<MyAdsBloc> _loadedBloc(_FakeMyAdsRepository repo) async {
  final bloc = MyAdsBloc(repository: repo);
  bloc.add(GetMyAdsRequested());
  await bloc.stream.firstWhere((s) => s is MyAdsLoaded);
  return bloc;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TokenManager.instance.init();
  });

  group('socketPayloadAsMap', () {
    test('converts Map<dynamic, dynamic> (what socket_io_client sends)', () {
      final Map<dynamic, dynamic> raw = {'adId': 'x', 'metrics': {'clickCount': 3}};
      final map = socketPayloadAsMap(raw);
      expect(map, isA<Map<String, dynamic>>());
      expect(map!['adId'], 'x');
      expect(socketPayloadAsMap(map['metrics'])!['clickCount'], 3);
    });

    test('returns null for non-map payloads', () {
      expect(socketPayloadAsMap('hello'), isNull);
      expect(socketPayloadAsMap(null), isNull);
      expect(socketPayloadAsMap([1, 2]), isNull);
    });
  });

  group('MyAdsBloc fetching', () {
    test('guest: no API call and no "no token" error', () async {
      final repo = _CountingMyAdsRepository();
      final bloc = MyAdsBloc(repository: repo);

      final states = await _run(bloc, GetMyAdsRequested());

      expect(repo.fetches, 0);
      expect(states.whereType<MyAdsFailure>(), isEmpty);
      await bloc.close();
    });

    test('refetch after a failure shows the loader, not the old error',
        () async {
      await TokenManager.instance.saveToken('t');
      final repo = _CountingMyAdsRepository()..failNext = true;
      final bloc = MyAdsBloc(repository: repo);
      bloc.add(GetMyAdsRequested());
      await bloc.stream.firstWhere((s) => s is MyAdsFailure);

      final states = await _run(bloc, GetMyAdsRequested());

      expect(states.first, isA<MyAdsLoading>());
      expect(states.last, isA<MyAdsLoaded>());
      await bloc.close();
    });
  });

  group('MyAdsBloc optimistic actions', () {
    setUp(() => TokenManager.instance.saveToken('t'));

    test('failed delete rolls back and keeps the list visible', () async {
      final repo = _FakeMyAdsRepository(
        actionResult: {'success': false, 'message': 'Not allowed'},
      );
      final bloc = await _loadedBloc(repo);

      final states = await _run(bloc, DeleteAdRequested(adId: 'a1'));

      expect((states.first as MyAdsLoaded).ads.map((a) => a.id), ['a2']);
      expect(states.whereType<MyAdsFailure>(), isEmpty);
      final last = states.last as MyAdsActionFailure;
      expect(last.message, 'Not allowed');
      expect(last.ads.map((a) => a.id), ['a1', 'a2']);
      await bloc.close();
    });

    test('network error on mark-sold rolls back with the error', () async {
      final repo = _FakeMyAdsRepository(actionResult: null, throwOnAction: true);
      final bloc = await _loadedBloc(repo);

      final states = await _run(bloc, MarkAdSoldRequested(adId: 'a1'));

      expect((states.first as MyAdsLoaded).ads.first.status, 'sold');
      final last = states.last as MyAdsActionFailure;
      expect(last.message, contains('network down'));
      expect(last.ads.first.status, 'active');
      await bloc.close();
    });

    test('successful delete re-syncs from the server', () async {
      final repo = _FakeMyAdsRepository(actionResult: {'success': true});
      final bloc = await _loadedBloc(repo);
      repo.serverAds = _response([{'_id': 'a2', 'status': 'active'}]);

      final states = await _run(bloc, DeleteAdRequested(adId: 'a1'));

      expect(states.last, isNot(isA<MyAdsActionFailure>()));
      expect((states.last as MyAdsLoaded).ads.map((a) => a.id), ['a2']);
      await bloc.close();
    });
  });

  group('logout clearing', () {
    test('InboxBloc ClearInbox resets to initial', () async {
      final bloc = InboxBloc();
      bloc.add(ClearInbox());
      expect(await bloc.stream.first, isA<InboxInitial>());
      await bloc.close();
    });

    test('NotificationBloc skips the request for guests', () async {
      final bloc = NotificationBloc();
      final states = <NotificationState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(FetchNotifications());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      // No loading/failure state: nothing was requested.
      expect(states, isEmpty);
      await sub.cancel();
      await bloc.close();
    });

    test('NotificationBloc ClearNotifications resets state', () async {
      final bloc = NotificationBloc();
      bloc.add(ClearNotifications());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.notifications, isEmpty);
      await bloc.close();
    });
  });
}
