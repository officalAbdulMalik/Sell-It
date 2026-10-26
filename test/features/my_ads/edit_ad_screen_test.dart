import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/dialogs/add_field_dialog.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

MyAdDetailResponseModel _detail(String title) =>
    MyAdDetailResponseModel.fromJson({
      'success': true,
      'data': {
        '_id': 'ad1',
        'title': {'en': title},
        'category': {'path': 'Electronics > Mobile Phones'},
        'attributes': [
          {'key': 'Brand', 'value': 'Apple'},
          {'key': 'Colour', 'value': 'Black'},
        ],
      },
    });

/// First fetch returns the pre-edit copy, later fetches the edited one.
class _FakeRepo extends MyAdsRepository {
  int fetches = 0;
  Map<String, dynamic>? savedBody;

  @override
  Future<MyAdDetailResponseModel> fetchAdDetail(String id) async =>
      _detail(++fetches == 1 ? 'Old title' : 'New title');

  @override
  Future<dynamic> editAd(String adId, Map<String, dynamic> data) async {
    savedBody = data;
    return {'success': true};
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TokenManager.instance.init();
  });

  Future<_FakeRepo> pumpEditScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final repo = _FakeRepo();
    final detailBloc = MyAdDetailBloc(repository: repo);
    // Global bloc still holding the stale (pre-edit) copy of this ad.
    detailBloc.add(const FetchMyAdDetail('ad1'));
    await tester.runAsync(
      () => detailBloc.stream.firstWhere((s) => s is MyAdDetailLoaded),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: detailBloc),
            BlocProvider(create: (_) => EditAdBloc(repository: repo)),
          ],
          child: const MaterialApp(home: EditAdScreen(adId: 'ad1')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return repo;
  }

  testWidgets('second edit shows the fresh data, not the stale copy',
      (tester) async {
    await pumpEditScreen(tester);
    expect(find.text('New title'), findsOneWidget);
    expect(find.text('Old title'), findsNothing);
  });

  testWidgets('Brand is listed once in the details card', (tester) async {
    await pumpEditScreen(tester);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Colour'), findsOneWidget);
  });

  testWidgets('Add new field opens the create-ad AddFieldDialog',
      (tester) async {
    await pumpEditScreen(tester);
    await tester.ensureVisible(find.text('Add new field'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add new field'));
    await tester.pumpAndSettle();
    expect(find.byType(AddFieldDialog), findsOneWidget);
  });

  testWidgets('Update sends details as attributes, Brand once',
      (tester) async {
    final repo = await pumpEditScreen(tester);
    await tester.ensureVisible(find.text('Update'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pump();
    await tester.pump();

    final attrs = repo.savedBody!['attributes'] as List;
    expect(attrs, [
      {'key': 'Brand', 'value': 'Apple'},
      {'key': 'Colour', 'value': 'Black'},
    ]);
  });
}
