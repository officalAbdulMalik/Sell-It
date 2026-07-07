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
    return SearchResponseModel(
      success: json['success'] as bool? ?? false,
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      totalPages: json['totalPages'] as int? ?? 1,
      ads:
          (json['ads'] as List<dynamic>?)
              ?.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
