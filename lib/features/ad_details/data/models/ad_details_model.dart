class AdDetailsAdditionalField {
  final String label;
  final String value;
  final String id;

  const AdDetailsAdditionalField({
    required this.label,
    required this.value,
    required this.id,
  });

  factory AdDetailsAdditionalField.fromJson(Map<String, dynamic> json) {
    return AdDetailsAdditionalField(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      id: json['_id']?.toString() ?? '',
    );
  }
}

class AdDetailsSeller {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String memberSince;
  final int totalListings;

  const AdDetailsSeller({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.memberSince,
    required this.totalListings,
  });

  factory AdDetailsSeller.fromJson(Map<String, dynamic> json) {
    return AdDetailsSeller(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ??
          json['phoneNumber']?.toString() ??
          json['mobile']?.toString(),
      memberSince: json['memberSince']?.toString() ?? '',
      totalListings: json['totalListings'] ?? 0,
    );
  }
}

class AdDetailsModel {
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
  final List<AdDetailsAdditionalField> additionalFields;
  final List<String> extractedImages;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String status;
  final String createdAt;
  final String updatedAt;
  final AdDetailsSeller? seller;

  const AdDetailsModel({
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
    this.videoUrl,
    this.thumbnailUrl,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.seller,
  });

  factory AdDetailsModel.fromJson(Map<String, dynamic> json) {
    return AdDetailsModel(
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
      additionalFields: () {
        if (json['additionalFields'] != null) {
          return (json['additionalFields'] as List)
              .map((e) => AdDetailsAdditionalField.fromJson(e))
              .toList();
        } else if (json['aiAnalysis'] != null &&
            json['aiAnalysis']['additionalFields'] != null) {
          return (json['aiAnalysis']['additionalFields'] as List)
              .map((e) => AdDetailsAdditionalField.fromJson(e))
              .toList();
        }
        return <AdDetailsAdditionalField>[];
      }(),
      extractedImages:
          (json['extractedImages'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['images'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      videoUrl: json['videoUrl']?.toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      seller: json['seller'] != null
          ? AdDetailsSeller.fromJson(json['seller'])
          : null,
    );
  }
}
