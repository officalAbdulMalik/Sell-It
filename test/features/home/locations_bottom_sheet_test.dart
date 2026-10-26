import 'dart:convert';

import 'package:cell_it/features/home/presentation/widgets/locations_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    // Geolocator has no platform implementation in tests; answer "disabled".
    for (final name in [
      'flutter.baseflow.com/geolocator',
      'flutter.baseflow.com/geolocator_android',
      'flutter.baseflow.com/geolocator_apple',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (_) async => false);
    }
  });

  Future<String?> openSheetAndPick(WidgetTester tester, String? city) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    String? picked;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  picked = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const LocationsBottomSheet(),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    if (city != null) {
      await tester.tap(find.text(city).first);
      await tester.pumpAndSettle();
    }
    return picked;
  }

  testWidgets('no fake recents when nothing was picked yet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openSheetAndPick(tester, null);

    expect(find.text('RECENT'), findsNothing);
    expect(find.text('Brooklyn, New York'), findsNothing);
    expect(find.text('POPULAR CITIES'), findsOneWidget);
  });

  testWidgets('picking a popular city saves it as the newest recent',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_locations': jsonEncode([
        {'city': 'Karachi', 'subtitle': 'Pakistan'},
      ]),
    });

    final picked = await openSheetAndPick(tester, 'Lahore');

    expect(picked, 'Lahore');
    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('recent_locations')!) as List;
    expect(saved.map((e) => e['city']), ['Lahore', 'Karachi']);
  });

  testWidgets('recents are shown, de-duplicated, newest first',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_locations': jsonEncode([
        {'city': 'Lahore', 'subtitle': 'Pakistan'},
        {'city': 'Karachi', 'subtitle': 'Pakistan'},
      ]),
    });
    await openSheetAndPick(tester, null);
    expect(find.text('RECENT'), findsOneWidget);

    // Re-picking Karachi from recents moves it to the front, no duplicate.
    await tester.tap(find.text('Karachi').first);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('recent_locations')!) as List;
    expect(saved.map((e) => e['city']), ['Karachi', 'Lahore']);
  });
}
