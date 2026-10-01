import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/analytics_tab.dart';

void main() {
  final Map<String, dynamic> sampleJson = {
    "success": true,
    "data": {
      "_id": "6ab66a598b583003afe3b24a",
      "adId": "00ab9751-4936-4ec9-bb87-40dbf108a555",
      "userId": {
        "_id": "6ab63f7b67d43d5bd224863f",
        "name": "bilal",
        "email": "bilal93@gmail.com"
      },
      "status": "active",
      "title": {
        "en": "White Ceramic Coffee Mug",
        "ur": "سفید سیرامک مگ"
      },
      "description": {
        "en": "Plain white ceramic coffee and tea mug. Simple standard mug suitable for home or desk use.",
        "ur": "سادہ سفید سیرامک کافی اور چائے کا مگ۔"
      },
      "flow": "goods",
      "condition": "used",
      "price": {
        "amount": 0,
        "currency": "PKR",
        "source": "seller"
      },
      "category": {
        "id": "Furniture & Home Decor::Kitchen Essentials",
        "path": "Furniture & Home Decor > Kitchen Essentials",
      },
      "location": {
        "type": "Point",
        "coordinates": [71.4562661, 33.9731029]
      },
      "city": "Multan",
      "address": "Multan, Punjab",
      "viewCount": 5,
      "clickCount": 3,
      "saveCount": 2,
      "chatCount": 2,
      "engagementScore": 17,
      "attributes": [
        {"key": "Colour", "value": "White"},
        {"key": "Material", "value": "Ceramic"}
      ],
      "createdAt": "2026-09-25T12:34:33.269Z",
      "updatedAt": "2026-09-28T11:44:33.129Z",
      "media": {
        "video": "https://example.com/video.mp4",
        "thumbnail": "https://example.com/thumb.webp"
      }
    },
    "analytics": {
      "viewCount": 5,
      "clickCount": 3,
      "saveCount": 2,
      "chatCount": 2,
      "engagementScore": 17,
      "totalLeads": 4,
      "conversionRate": "66.7%",
      "todayViews": 0,
      "todayClicks": 0,
      "todaySaves": 0,
      "todayChats": 0,
      "viewsChange": 0,
      "clicksChange": 0,
      "savesChange": 0,
      "chatsChange": 0,
      "leadsChange": 0,
      "convRateChange": 0
    },
    "weeklyData": [
      {"date": "2026-09-24", "day": "Thu", "views": 0, "clicks": 0, "saves": 0, "chats": 0},
      {"date": "2026-09-25", "day": "Fri", "views": 0, "clicks": 0, "saves": 0, "chats": 0},
      {"date": "2026-09-26", "day": "Sat", "views": 0, "clicks": 0, "saves": 0, "chats": 0},
      {"date": "2026-09-27", "day": "Sun", "views": 0, "clicks": 0, "saves": 0, "chats": 0},
      {"date": "2026-09-28", "day": "Mon", "views": 1, "clicks": 3, "saves": 1, "chats": 2},
      {"date": "2026-09-29", "day": "Tue", "views": 0, "clicks": 0, "saves": 0, "chats": 0},
      {"date": "2026-09-30", "day": "Wed", "views": 0, "clicks": 0, "saves": 0, "chats": 0}
    ]
  };

  final mockAd = MyAdModel(
    id: '00ab9751-4936-4ec9-bb87-40dbf108a555',
    title: 'White Ceramic Coffee Mug',
    price: 'PKR 0',
    location: 'Multan',
    date: 'Sep 25',
    category: 'Kitchen Essentials',
    adNumber: '#108a555',
    media: MyAdMedia(video: '', thumbnail: ''),
    status: 'active',
    views: 5,
    likes: 2,
    comments: 2,
    shares: 0,
    clickCount: 3,
    engagementScore: 17,
    description: 'Test description',
    city: 'Multan',
    address: 'Multan, Punjab',
    extractedImages: [],
    condition: 'used',
  );

  test('MyAdDetailResponseModel parses weeklyData and analytics correctly from API response', () {
    final model = MyAdDetailResponseModel.fromJson(sampleJson);

    expect(model.success, isTrue);
    expect(model.weeklyData.length, equals(7));
    expect(model.weeklyData[4].day, equals('Mon'));
    expect(model.weeklyData[4].views, equals(1));
    expect(model.weeklyData[4].clicks, equals(3));
    expect(model.weeklyData[4].saves, equals(1));
    expect(model.weeklyData[4].chats, equals(2));

    expect(model.analytics, isNotNull);
    expect(model.analytics!.weeklyViews, equals([0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0]));
    expect(model.analytics!.weeklyData.length, equals(7));
    expect(model.analytics!.conversionRate, equals('66.7%'));
    expect(model.analytics!.totalViews, equals(5));
    expect(model.analytics!.clickCount, equals(3));
  });

  test('AdWeeklyDataModel derives day from date if day is empty', () {
    final item = AdWeeklyDataModel.fromJson({
      'date': '2026-09-28',
      'views': '3',
      'clicks': '5',
    });
    expect(item.day, equals('Mon'));
    expect(item.views, equals(3));
    expect(item.clicks, equals(5));
  });

  test('MyAdDetailResponseModel handles snake_case weekly_data and string fields', () {
    final snakeCaseJson = {
      'status': 'success',
      'data': {
        '_id': 'ad_123',
        'title': {'en': 'Test'},
        'weekly_data': [
          {'date': '2026-09-24', 'day': 'Thu', 'views': '0'},
          {'date': '2026-09-25', 'day': 'Fri', 'views': '2'},
        ],
      },
    };
    final model = MyAdDetailResponseModel.fromJson(snakeCaseJson);
    expect(model.success, isTrue);
    expect(model.weeklyData.length, equals(2));
    expect(model.weeklyData[1].day, equals('Fri'));
    expect(model.weeklyData[1].views, equals(2));
  });

  testWidgets('AnalyticsTab renders WeeklyChart when weeklyData is present', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final model = MyAdDetailResponseModel.fromJson(sampleJson);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AnalyticsTab(
                ad: mockAd,
                detailResponse: model,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WeeklyChart), findsOneWidget);
    expect(find.text('No views recorded yet this week'), findsNothing);
    expect(find.text('66.7%'), findsOneWidget);
    expect(find.text('Total Views'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });
}
