class PublicProfileResponseModel {
  bool? success;
  PublicProfileData? data;

  PublicProfileResponseModel({this.success, this.data});

  PublicProfileResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null
        ? PublicProfileData.fromJson(json['data'])
        : null;
  }
}

class PublicProfileData {
  bool? isOwner;
  PublicProfileInfo? profile;
  Performance? performance;
  PublishedListings? publishedListings;
  PublishedListings? soldAds;
  int? itemsSold;

  PublicProfileData({
    this.isOwner,
    this.profile,
    this.performance,
    this.publishedListings,
    this.soldAds,
    this.itemsSold,
  });

  PublicProfileData.fromJson(Map<String, dynamic> json) {
    isOwner = json['isOwner'];
    profile = json['profile'] != null
        ? PublicProfileInfo.fromJson(json['profile'])
        : null;
    performance = json['performance'] != null
        ? Performance.fromJson(json['performance'])
        : null;
    publishedListings = json['publishedListings'] != null
        ? PublishedListings.fromJson(json['publishedListings'])
        : null;
    soldAds = json['soldAds'] != null
        ? PublishedListings.fromJson(json['soldAds'])
        : null;
    itemsSold = json['itemsSold'];
  }
}

class PublicProfileInfo {
  String? about;
  String? address;
  String? profileImage;
  String? id;
  String? name;
  String? createdAt;
  String? phone;

  PublicProfileInfo({
    this.about,
    this.address,
    this.profileImage,
    this.id,
    this.name,
    this.createdAt,
    this.phone,
  });

  PublicProfileInfo.fromJson(Map<String, dynamic> json) {
    about = (json['bio'] != null && json['bio'].toString().trim().isNotEmpty)
        ? json['bio']
        : json['about'];
    address = json['address'] ?? json['location'];
    profileImage = json['profileImage'];
    id = json['_id'];
    name = json['name'];
    createdAt = json['createdAt'];
    phone = json['phone'];
  }
}

class Performance {
  String? avgResponseTime;
  String? responseRate;
  String? lastResponded;

  Performance({this.avgResponseTime, this.responseRate, this.lastResponded});

  Performance.fromJson(Map<String, dynamic> json) {
    avgResponseTime = json['avgResponseTime']?.toString();
    responseRate = json['responseRate']?.toString();
    lastResponded = json['lastResponded']?.toString();
  }
}

class PublishedListings {
  int? count;
  int? totalPages;
  int? page;
  List<ListingData>? data;

  PublishedListings({this.count, this.totalPages, this.page, this.data});

  PublishedListings.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    totalPages = json['totalPages'];
    page = json['page'];
    if (json['data'] != null) {
      data = <ListingData>[];
      json['data'].forEach((v) {
        data!.add(ListingData.fromJson(v));
      });
    }
  }
}

class ListingData {
  AiAnalysis? aiAnalysis;
  String? id;
  List<String>? extractedImages;
  String? createdAt;
  String? thumbnailUrl;
  String? videoUrl;

  ListingData({
    this.aiAnalysis,
    this.id,
    this.extractedImages,
    this.createdAt,
    this.thumbnailUrl,
    this.videoUrl,
  });

  ListingData.fromJson(Map<String, dynamic> json) {
    aiAnalysis = json['aiAnalysis'] != null
        ? AiAnalysis.fromJson(json['aiAnalysis'])
        : null;
    id = json['_id'];
    if (json['extractedImages'] != null) {
      extractedImages = json['extractedImages'].cast<String>();
    }
    createdAt = json['createdAt'];
    thumbnailUrl = json['thumbnailUrl'];
    videoUrl = json['videoUrl'];
  }
}

class AiAnalysis {
  String? suggestedTitle;
  int? estimatedMarketPrice;

  AiAnalysis({this.suggestedTitle, this.estimatedMarketPrice});

  AiAnalysis.fromJson(Map<String, dynamic> json) {
    suggestedTitle = json['suggestedTitle']?.toString();
    final rawPrice = json['estimatedMarketPrice'];
    if (rawPrice != null) {
      estimatedMarketPrice = (rawPrice is int)
          ? rawPrice
          : (rawPrice is double)
          ? rawPrice.toInt()
          : int.tryParse(rawPrice.toString());
    }
  }
}
