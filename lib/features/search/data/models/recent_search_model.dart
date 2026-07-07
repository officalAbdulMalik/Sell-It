class RecentSearchModel {
  final String id;
  final String query;
  final String updatedAt;

  const RecentSearchModel({
    required this.id,
    required this.query,
    required this.updatedAt,
  });

  factory RecentSearchModel.fromJson(Map<String, dynamic> json) {
    return RecentSearchModel(
      id: json['_id'] as String? ?? '',
      query: json['query'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }
}
