// ── Old model used by the update-assessment / patch flow ─────────────────────

class AnalyzeVideoAdditionalField {
  final String label;
  final String value;

  const AnalyzeVideoAdditionalField({required this.label, required this.value});

  factory AnalyzeVideoAdditionalField.fromJson(Map<String, dynamic> json) {
    return AnalyzeVideoAdditionalField(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'label': label, 'value': value};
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
      additionalFields:
          (json['additionalFields'] as List?)
              ?.map(
                (e) => AnalyzeVideoAdditionalField.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
      extractedImages:
          (json['extractedImages'] as List<dynamic>?)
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

// ── New model for POST buyback/analyze response ───────────────────────────────

class BuybackAnalyzeDetails {
  final String brand;
  final String model;
  final String storage;
  final String screenCondition;
  final String bodyCondition;
  final String processor;
  final String memory;
  final String year;

  const BuybackAnalyzeDetails({
    required this.brand,
    required this.model,
    required this.storage,
    required this.screenCondition,
    required this.bodyCondition,
    this.processor = '',
    this.memory = '',
    this.year = '',
  });

  factory BuybackAnalyzeDetails.fromJson(Map<String, dynamic> json) {
    return BuybackAnalyzeDetails(
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      storage: json['storage']?.toString() ?? '',
      screenCondition: json['screenCondition']?.toString() ?? '',
      bodyCondition: json['bodyCondition']?.toString() ?? '',
      processor: json['processor']?.toString() ?? '',
      memory: json['memory']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
    );
  }

  factory BuybackAnalyzeDetails.empty() {
    return const BuybackAnalyzeDetails(
      brand: '',
      model: '',
      storage: '',
      screenCondition: '',
      bodyCondition: '',
      processor: '',
      memory: '',
      year: '',
    );
  }

  BuybackAnalyzeDetails copyWith({
    String? brand,
    String? model,
    String? storage,
    String? screenCondition,
    String? bodyCondition,
    String? processor,
    String? memory,
    String? year,
  }) {
    return BuybackAnalyzeDetails(
      brand: brand ?? this.brand,
      model: model ?? this.model,
      storage: storage ?? this.storage,
      screenCondition: screenCondition ?? this.screenCondition,
      bodyCondition: bodyCondition ?? this.bodyCondition,
      processor: processor ?? this.processor,
      memory: memory ?? this.memory,
      year: year ?? this.year,
    );
  }
}

class BuybackAnalyzeResponseModel {
  final String assessmentId;
  final String title;
  final String category;
  final String condition;
  final num suggestedPrice;
  final String description;
  final BuybackAnalyzeDetails details;
  final String? videoUrl;

  /// Network URLs returned from the API (if any)
  final List<String> extractedImages;

  /// Local file paths for extracted video frames + user-picked images.
  /// These are shown in the Review screen carousel.
  final List<String> localImagePaths;

  final List<AnalyzeVideoAdditionalField> additionalFields;

  const BuybackAnalyzeResponseModel({
    required this.assessmentId,
    required this.title,
    required this.category,
    required this.condition,
    required this.suggestedPrice,
    required this.description,
    required this.details,
    this.videoUrl,
    this.extractedImages = const [],
    this.localImagePaths = const [],
    this.additionalFields = const [],
  });

  factory BuybackAnalyzeResponseModel.empty() {
    return BuybackAnalyzeResponseModel(
      assessmentId: '',
      title: '',
      category: '',
      condition: '',
      suggestedPrice: 0,
      description: '',
      details: BuybackAnalyzeDetails.empty(),
      videoUrl: null,
      additionalFields: [],
    );
  }

  factory BuybackAnalyzeResponseModel.fromJson(
    Map<String, dynamic> json, {
    List<String> localImagePaths = const [],
  }) {
    final detailsJson = json['details'];
    return BuybackAnalyzeResponseModel(
      assessmentId:
          json['assessmentId']?.toString() ??
          json['_id']?.toString() ??
          json['id']?.toString() ??
          '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      condition: json['condition']?.toString() ?? '',
      suggestedPrice: json['suggestedPrice'] ?? 0,
      description: json['description']?.toString() ?? '',
      details: detailsJson != null
          ? BuybackAnalyzeDetails.fromJson(
              Map<String, dynamic>.from(detailsJson),
            )
          : BuybackAnalyzeDetails.empty(),
      videoUrl: json['videoUrl']?.toString(),
      extractedImages:
          (json['extractedImages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      localImagePaths: localImagePaths,
    );
  }

  BuybackAnalyzeResponseModel copyWith({
    String? assessmentId,
    String? title,
    String? category,
    String? condition,
    num? suggestedPrice,
    String? description,
    BuybackAnalyzeDetails? details,
    String? videoUrl,
    List<String>? extractedImages,
    List<String>? localImagePaths,
    List<AnalyzeVideoAdditionalField>? additionalFields,
  }) {
    return BuybackAnalyzeResponseModel(
      assessmentId: assessmentId ?? this.assessmentId,
      title: title ?? this.title,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      suggestedPrice: suggestedPrice ?? this.suggestedPrice,
      description: description ?? this.description,
      details: details ?? this.details,
      videoUrl: videoUrl ?? this.videoUrl,
      extractedImages: extractedImages ?? this.extractedImages,
      localImagePaths: localImagePaths ?? this.localImagePaths,
      additionalFields: additionalFields ?? this.additionalFields,
    );
  }
}
