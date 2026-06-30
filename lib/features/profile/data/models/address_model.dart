class AddressModel {
  final String id;
  final String name;
  final String phone;
  final String streetAddress;
  final String cityArea;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.streetAddress,
    required this.cityArea,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      streetAddress: json['streetAddress'] as String? ?? '',
      cityArea: json['cityArea'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'streetAddress': streetAddress,
      'cityArea': cityArea,
      'isDefault': isDefault,
    };
  }

  AddressModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? streetAddress,
    String? cityArea,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      streetAddress: streetAddress ?? this.streetAddress,
      cityArea: cityArea ?? this.cityArea,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
