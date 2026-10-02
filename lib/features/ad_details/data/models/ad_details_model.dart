import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/thumbnail_resolver.dart';

class AdDetailsAdditionalField {
  final String label;
  final String value;
  final String id;

  const AdDetailsAdditionalField({
    required this.label,
    required this.value,
    required this.id,
  });

  /// The listing schema's free-form attributes use `key`/`value`
  /// (`{"key": "Brand", "value": "Apple"}`); the older shape used
  /// `label`/`value`. Both are accepted here.
  factory AdDetailsAdditionalField.fromJson(Map<String, dynamic> json) {
    return AdDetailsAdditionalField(
      label: (json['label'] ?? json['key'])?.toString() ?? '',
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

  /// Accepts both the old flat buyback shape and the current listing schema
  /// (`title`/`description` as `{en, ur, ...}` locale maps, `price:
  /// {amount, ...}`, `category: {id, path, ...}`, `attributes: [{key,
  /// value}]` instead of a fixed device schema, and files under `media`
  /// instead of top-level `videoUrl`/`thumbnailUrl`).
  factory AdDetailsModel.fromJson(Map<String, dynamic> json) {
    final priceJson = json['price'];
    final categoryJson = json['category'];
    final mediaJson = json['media'];
    final title = json['title'];
    final description = json['description'];

    final attributes =
        ((json['attributes'] ?? json['additionalFields']) as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        const <Map<String, dynamic>>[];

    String attributeValue(String key) {
      for (final attr in attributes) {
        if (attr['key']?.toString().toLowerCase() == key.toLowerCase()) {
          return attr['value']?.toString() ?? '';
        }
      }
      return '';
    }

    return AdDetailsModel(
      assessmentId:
          json['adId']?.toString() ??
          json['assessmentId']?.toString() ??
          json['_id']?.toString() ??
          '',
      suggestedTitle: title is Map
          ? localizedText(title)
          : (json['suggestedTitle']?.toString() ?? title?.toString() ?? ''),
      brand: json['brand']?.toString() ?? attributeValue('Brand'),
      model: json['model']?.toString() ?? attributeValue('Model'),
      detectedCondition:
          json['detectedCondition']?.toString() ??
          json['condition']?.toString() ??
          '',
      estimatedMarketPrice: priceJson is Map
          ? (priceJson['amount'] as num? ?? 0)
          : (json['estimatedMarketPrice'] as num? ?? 0),
      category: categoryJson is Map
          ? (categoryJson['path']?.toString() ??
                categoryJson['id']?.toString() ??
                '')
          : categoryJson?.toString() ?? '',
      description: description is Map
          ? localizedText(description)
          : description?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      processor: json['processor']?.toString() ?? '',
      memory: json['memory']?.toString() ?? '',
      storage: json['storage']?.toString() ?? '',
      additionalFields: attributes
          .where((attr) {
            final key = attr['key']?.toString().toLowerCase() ?? '';
            return key != 'brand' && key != 'model';
          })
          .map(AdDetailsAdditionalField.fromJson)
          .toList(),
      extractedImages:
          (json['extractedImages'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['images'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      videoUrl:
          (mediaJson is Map ? mediaJson['video']?.toString() : null) ??
          json['videoUrl']?.toString(),
      thumbnailUrl:
          (mediaJson is Map ? resolveThumbnailField(mediaJson['thumbnail']) : null) ??
          resolveThumbnailField(json['thumbnailUrl']),
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      seller: json['seller'] != null
          ? AdDetailsSeller.fromJson(json['seller'])
          : null,
    );
  }
}
