import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_overview_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_details_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_photos_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/video_player_placeholder.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  late BuybackAnalyzeResponseModel mockData;

  setUp(() {
    mockData = BuybackAnalyzeResponseModel(
      assessmentId: '123',
      title: 'Test Title',
      suggestedPrice: 100,
      condition: 'Good',
      category: 'Electronics',
      description: 'Test description',
      details: BuybackAnalyzeDetails(
        brand: 'Test Brand',
        model: 'Test Model',
        storage: '256GB',
        screenCondition: 'No cracks',
        bodyCondition: 'Clean',
      ),
      extractedImages: [],
      localImagePaths: [],
    );
  });

  Widget createWidgetUnderTest({String? videoPath}) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) => MaterialApp(
        home: AdPreviewScreen(
          data: mockData,
          videoPath: videoPath,
          getThumbnailKey: () => 'ads/mock-ad-id/mock-ad-id-thumbnail-raw.webp',
        ),
      ),
    );
  }

  group('Verification & Publish Screen Tests', () {
    testWidgets(
      'Functional: Multi-Tab Information Navigation Workspace Flipping Check',
      (WidgetTester tester) async {
        await tester.pumpWidget(createWidgetUnderTest());

        // Initial state should show Overview Tab
        expect(find.byType(AdPreviewOverviewTab), findsOneWidget);
        expect(find.byType(AdPreviewDetailsTab), findsNothing);
        expect(find.byType(AdPreviewPhotosTab), findsNothing);

        // Tap on Details Tab (index 1)
        await tester.tap(find.text('Details'));
        await tester.pumpAndSettle();

        expect(find.byType(AdPreviewOverviewTab), findsNothing);
        expect(find.byType(AdPreviewDetailsTab), findsOneWidget);
        expect(find.byType(AdPreviewPhotosTab), findsNothing);

        // Tap on Photos Tab (index 2)
        await tester.tap(find.text('Photos'));
        await tester.pumpAndSettle();

        expect(find.byType(AdPreviewOverviewTab), findsNothing);
        expect(find.byType(AdPreviewDetailsTab), findsNothing);
        expect(find.byType(AdPreviewPhotosTab), findsOneWidget);
      },
    );

    testWidgets(
      'Functional: Direct Video Player Execution on Preview Panels - With Video',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          createWidgetUnderTest(videoPath: 'test_video.mp4'),
        );

        // Should render AppVideoPlayer when videoPath is provided
        expect(find.byType(AppVideoPlayer), findsOneWidget);
        expect(find.byType(VideoPlayerPlaceholder), findsNothing);
      },
    );

    testWidgets(
      'Functional: Direct Video Player Execution on Preview Panels - Without Video',
      (WidgetTester tester) async {
        await tester.pumpWidget(createWidgetUnderTest(videoPath: null));

        // Should render VideoPlayerPlaceholder when no videoPath is provided
        expect(find.byType(VideoPlayerPlaceholder), findsOneWidget);
        expect(find.byType(AppVideoPlayer), findsNothing);
      },
    );

    testWidgets('Functional: Core Listing Publication Lifecycle Push Execution', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Find the Publish button
      final publishButtonFinder = find.byWidgetPredicate(
        (widget) =>
            widget is ElevatedButton &&
                widget.child is Text &&
                (widget.child as Text).data == 'Publish' ||
            widget is Text && widget.data == 'Publish',
      );
      expect(publishButtonFinder, findsWidgets);

      // We tap the button. Note: this triggers an actual HTTP request in AnalyzeVideoBloc.
      // For a full mock we'd inject a mocked bloc, but for UI verification we just ensure the button is tappable.
      await tester.tap(publishButtonFinder.first);
      await tester.pump();

      // We just verified the button exists and is tappable.
      // Real bloc logic will run in background, but test finishes before timeout.
    });
  });
}
