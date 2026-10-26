import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mimics MainNavigationScreen: several kept-alive tab Scaffolds side by side.
Widget _tabs({required bool outerScaffold}) {
  final tabs = Stack(
    children: [
      const Offstage(child: Scaffold(body: Text('home'))),
      Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              ElevatedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Row(children: [Text('Saved')])),
                ),
                child: const Text('snack'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const Scaffold()),
                ),
                child: const Text('push'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
  return MaterialApp(home: outerScaffold ? Scaffold(body: tabs) : tabs);
}

Future<void> _snackThenPush(WidgetTester tester) async {
  await tester.tap(find.text('snack'));
  await tester.pump();
  await tester.tap(find.text('push'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('without an outer Scaffold the SnackBar is duplicated (bug)',
      (tester) async {
    await tester.pumpWidget(_tabs(outerScaffold: false));
    await _snackThenPush(tester);
    expect(
      tester.takeException().toString(),
      contains('multiple heroes that share the same tag'),
    );
  });

  testWidgets('outer Scaffold renders the SnackBar once, no Hero crash',
      (tester) async {
    await tester.pumpWidget(_tabs(outerScaffold: true));
    await tester.tap(find.text('snack'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.tap(find.text('push'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('inline ReviewBottomButton is as wide as its parent',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(key: Key('card'), width: double.infinity),
                  ReviewBottomButton(
                    label: 'Update',
                    isFixed: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final cardWidth = tester.getSize(find.byKey(const Key('card'))).width;
    final buttonWidth = tester.getSize(find.byType(ElevatedButton)).width;
    expect(buttonWidth, cardWidth);
  });
}
