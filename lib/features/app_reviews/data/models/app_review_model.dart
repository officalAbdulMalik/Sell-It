class AppReviewResponse {
  final bool? success;
  final String? message;
  final AppReviewData? data;

  AppReviewResponse({this.success, this.message, this.data});

  factory AppReviewResponse.fromJson(Map<String, dynamic> json) {
    return AppReviewResponse(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null ? AppReviewData.fromJson(json['data']) : null,
    );
  }
}

class AppReviewData {
  final List<AppReviewModel>? reviews;
  final PaginationModel? pagination;
  final num? averageRating;

  AppReviewData({this.reviews, this.pagination, this.averageRating});

  factory AppReviewData.fromJson(Map<String, dynamic> json) {
    return AppReviewData(
      reviews: json['reviews'] != null
          ? (json['reviews'] as List).map((i) => AppReviewModel.fromJson(i)).toList()
          : null,
      pagination: json['pagination'] != null
          ? PaginationModel.fromJson(json['pagination'])
          : null,
      averageRating: json['averageRating'],
    );
  }
}

class AppReviewModel {
  final String? id;
  final dynamic user;
  final int? v;
  final String? createdAt;
  final String? feedback;
  final String? platform;
  final int? rating;
  final String? updatedAt;

  AppReviewModel({
    this.id,
    this.user,
    this.v,
    this.createdAt,
    this.feedback,
    this.platform,
    this.rating,
    this.updatedAt,
  });

  factory AppReviewModel.fromJson(Map<String, dynamic> json) {
    return AppReviewModel(
      id: json['_id'],
      user: json['user'],
      v: json['__v'],
      createdAt: json['createdAt'],
      feedback: json['feedback'],
      platform: json['platform'],
      rating: json['rating'],
      updatedAt: json['updatedAt'],
    );
  }

  AppReviewUserModel? get userData {
    if (user is Map<String, dynamic>) {
      return AppReviewUserModel.fromJson(user as Map<String, dynamic>);
    }
    return null;
  }

  String? get userId {
    if (user is String) {
      return user as String;
    } else if (user is Map<String, dynamic>) {
      return user['_id'];
    }
    return null;
  }
}

class AppReviewUserModel {
  final String? id;
  final String? name;
  final String? email;
  final String? profileImage;

  AppReviewUserModel({this.id, this.name, this.email, this.profileImage});

  factory AppReviewUserModel.fromJson(Map<String, dynamic> json) {
    return AppReviewUserModel(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      profileImage: json['profileImage'],
    );
  }
}

class PaginationModel {
  final int? total;
  final int? page;
  final int? limit;
  final int? pages;

  PaginationModel({this.total, this.page, this.limit, this.pages});

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      pages: json['pages'],
    );
  }
}
