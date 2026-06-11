class AnalyzeVideoAdditionalField {
  final String label;
  final String value;

  const AnalyzeVideoAdditionalField({
    required this.label,
    required this.value,
  });

  factory AnalyzeVideoAdditionalField.fromJson(Map<String, dynamic> json) {
    return AnalyzeVideoAdditionalField(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
    };
  }
}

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
  final List<AnalyzeVideoAdditionalField> additionalFields;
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
      additionalFields: (json['additionalFields'] as List?)
              ?.map((e) => AnalyzeVideoAdditionalField.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
      extractedImages: (json['extractedImages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  AnalyzeVideoResponseModel copyWith({
    String? assessmentId,
    String? suggestedTitle,
    String? brand,
    String? model,
    String? detectedCondition,
    num? estimatedMarketPrice,
    String? category,
    String? description,
    String? year,
    String? processor,
    String? memory,
    String? storage,
    List<AnalyzeVideoAdditionalField>? additionalFields,
    List<String>? extractedImages,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return AnalyzeVideoResponseModel(
      assessmentId: assessmentId ?? this.assessmentId,
      suggestedTitle: suggestedTitle ?? this.suggestedTitle,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      detectedCondition: detectedCondition ?? this.detectedCondition,
      estimatedMarketPrice: estimatedMarketPrice ?? this.estimatedMarketPrice,
      category: category ?? this.category,
      description: description ?? this.description,
      year: year ?? this.year,
      processor: processor ?? this.processor,
      memory: memory ?? this.memory,
      storage: storage ?? this.storage,
      additionalFields: additionalFields ?? this.additionalFields,
      extractedImages: extractedImages ?? this.extractedImages,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

