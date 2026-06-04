class AnalyzeVideoResponseModel {
  final String assessmentId;
  final String suggestedTitle;
  final String brand;
  final String model;
  final String detectedCondition;
  final num estimatedMarketPrice;
  final String category;
  final String description;
  final String year;
  final String processor;
  final String memory;
  final String storage;
  final List<dynamic> additionalFields;
  final List<String> extractedImages;
  final String status;
  final String createdAt;
  final String updatedAt;

  AnalyzeVideoResponseModel({
    required this.assessmentId,
    required this.suggestedTitle,
    required this.brand,
    required this.model,
    required this.detectedCondition,
    required this.estimatedMarketPrice,
    required this.category,
    required this.description,
    required this.year,
    required this.processor,
    required this.memory,
    required this.storage,
    required this.additionalFields,
    required this.extractedImages,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnalyzeVideoResponseModel.empty() {
    return AnalyzeVideoResponseModel(
      assessmentId: '',
      suggestedTitle: '',
      brand: '',
      model: '',
      detectedCondition: '',
      estimatedMarketPrice: 0,
      category: '',
      description: '',
      year: '',
      processor: '',
      memory: '',
      storage: '',
      additionalFields: [],
      extractedImages: [],
      status: '',
      createdAt: '',
      updatedAt: '',
    );
  }

  factory AnalyzeVideoResponseModel.fromJson(Map<String, dynamic> json) {
    return AnalyzeVideoResponseModel(
      assessmentId: json['assessmentId']?.toString() ?? '',
      suggestedTitle: json['suggestedTitle']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      detectedCondition: json['detectedCondition']?.toString() ?? '',
      estimatedMarketPrice: json['estimatedMarketPrice'] ?? 0,
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      processor: json['processor']?.toString() ?? '',
      memory: json['memory']?.toString() ?? '',
      storage: json['storage']?.toString() ?? '',
      additionalFields: json['additionalFields'] ?? [],
      extractedImages: (json['extractedImages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }
}
