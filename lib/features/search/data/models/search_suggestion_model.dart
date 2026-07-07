class SearchSuggestionModel {
  final String id;
  final String title;

  const SearchSuggestionModel({required this.id, required this.title});

  factory SearchSuggestionModel.fromJson(Map<String, dynamic> json) {
    return SearchSuggestionModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
    );
  }
}
