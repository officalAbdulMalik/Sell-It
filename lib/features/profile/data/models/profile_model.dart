class ProfileResponseModel {
  final bool? success;
  final ProfileDataModel? data;

  ProfileResponseModel({this.success, this.data});

  factory ProfileResponseModel.fromJson(Map<String, dynamic> json) {
    return ProfileResponseModel(
      success: json['success'] as bool?,
      data: json['data'] != null
          ? ProfileDataModel.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'data': data?.toJson()};
  }
}

class ProfileDataModel {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? about;
  final String? address;
  final String? profileImage;
  final String? gender;
  final String? dateOfBirth;
  final bool? emailVerified;
  final bool? isVerified;
  final int? extraAdCredits;
  final String? authProvider;
  final String? createdAt;
  final String? updatedAt;

  ProfileDataModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.about,
    this.address,
    this.profileImage,
    this.gender,
    this.dateOfBirth,
    this.emailVerified,
    this.isVerified,
    this.extraAdCredits,
    this.authProvider,
    this.createdAt,
    this.updatedAt,
  });

  factory ProfileDataModel.fromJson(Map<String, dynamic> json) {
    return ProfileDataModel(
      id: json['_id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      about: (json['about'] as String?) ?? (json['bio'] as String?),
      address: json['address'] as String?,
      profileImage: json['profileImage'] as String?,
      gender: json['gender'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      emailVerified: json['emailVerified'] as bool?,
      isVerified: json['isVerified'] as bool?,
      extraAdCredits: json['extraAdCredits'] as int?,
      authProvider: json['authProvider'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'about': about,
      'address': address,
      'profileImage': profileImage,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'emailVerified': emailVerified,
      'isVerified': isVerified,
      'extraAdCredits': extraAdCredits,
      'authProvider': authProvider,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
