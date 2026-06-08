class MyAdModel {
  final String assessmentId;
  final String suggestedTitle;
  final String category;
  final String description;
  final String detectedCondition;
  final List<String> extractedImages;
  final String status;
  final String createdAt;

  MyAdModel({
    required this.assessmentId,
    required this.suggestedTitle,
    required this.category,
    required this.description,
    required this.detectedCondition,
    required this.extractedImages,
    required this.status,
    required this.createdAt,
  });

  factory MyAdModel.fromJson(Map<String, dynamic> json) {
    return MyAdModel(
      assessmentId: json['assessmentId'] ?? '',
      suggestedTitle: json['suggestedTitle'] ?? 'No Title',
      category: json['category'] ?? 'Uncategorized',
      description: json['description'] ?? '',
      detectedCondition: json['detectedCondition'] ?? 'Unknown',
      extractedImages: (json['extractedImages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}
