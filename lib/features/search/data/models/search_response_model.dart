import 'package:cell_it/features/home/data/models/feed_item_model.dart';

class SearchResponseModel {
  final bool success;
  final int total;
  final int page;
  final int totalPages;
  final List<FeedItemModel> ads;

  const SearchResponseModel({
    required this.success,
    required this.total,
    required this.page,
    required this.totalPages,
    required this.ads,
  });

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    // Support both the /search response format (ads) and
    // the /marketplace/feed response format (recentlyViewed + popularProducts)
    List<FeedItemModel> parsedAds = [];

    if (json.containsKey('ads')) {
      parsedAds =
          (json['ads'] as List<dynamic>?)
              ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
    } else if (json.containsKey('data')) {
      final data = json['data'];
      if (data is List) {
        parsedAds = data
            .map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (data is Map && data.containsKey('ads')) {
        parsedAds = (data['ads'] as List<dynamic>?)
                ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
      }
    } else if (json.containsKey('items')) {
      parsedAds =
          (json['items'] as List<dynamic>?)
              ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
    } else {
      final recentlyViewed =
          (json['recentlyViewed'] as List<dynamic>?)
              ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final popularProducts =
          (json['popularProducts'] as List<dynamic>?)
              ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      // Merge and deduplicate by id
      final seen = <String>{};
      for (final item in [...recentlyViewed, ...popularProducts]) {
        if (seen.add(item.id)) parsedAds.add(item);
      }
    }

    final pagination = json['pagination'] as Map<String, dynamic>?;
    return SearchResponseModel(
      success: json['success'] as bool? ?? false,
      total: json['total'] as int? ?? pagination?['totalItems'] as int? ?? 0,
      page: json['page'] as int? ?? pagination?['currentPage'] as int? ?? 1,
      totalPages:
          json['totalPages'] as int? ?? pagination?['totalPages'] as int? ?? 1,
      ads: parsedAds,
    );
  }
}
