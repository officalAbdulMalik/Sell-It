import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/details_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Brand from attributes is shown only once', (tester) async {
    // Brand/Model on aiAnalysis are derived from these same attributes.
    final detail = MyAdDetailResponseModel.fromJson({
      'success': true,
      'data': {
        '_id': 'a1',
        'attributes': [
          {'key': 'Brand', 'value': 'Apple'},
          {'key': 'Model', 'value': 'MacBook Pro'},
          {'key': 'Color', 'value': 'Silver'},
        ],
      },
    });
    final ad = MyAdModel.fromJson({'_id': 'a1', 'price': 1000});

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DetailsTab(ad: ad, detailResponse: detail),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Model'), findsOneWidget);
    expect(find.text('Color'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
  });
}
