class MyAdModel {
  final String id;
  final String title;
  final String price;
  final String location;
  final String date;
  final String category;
  final String adNumber;
  final String imageUrl;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String status; // 'active', 'pending', 'rejected', 'inactive'
  final String? badge; // 'featured', 'trending', null
  final String? rejectionTitle; // e.g. 'Policy Violation', 'Missing Images'
  final String? rejectionReason; // shown for rejected ads
  final String? condition;
  final int views;
  final int likes;
  final int comments;
  final int shares;

  MyAdModel({
    required this.id,
    required this.title,
    required this.price,
    required this.location,
    required this.date,
    required this.category,
    required this.adNumber,
    required this.imageUrl,
    this.videoUrl,
    this.thumbnailUrl,
    required this.status,
    this.badge,
    this.condition,
    this.rejectionTitle,
    this.rejectionReason,
    this.views = 0,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
  });

  factory MyAdModel.fromJson(Map<String, dynamic> json) {
    return MyAdModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'No Title',
      price: json['price'] ?? 'N/A',
      location: json['location'] ?? '',
      date: json['date'] ?? '',
      category: json['category'] ?? 'Uncategorized',
      adNumber: json['adNumber'] ?? '',
      imageUrl: json['imageUrl'] ?? json['thumbnailUrl'] ?? '',
      videoUrl: json['videoUrl'],
      thumbnailUrl: json['thumbnailUrl'],
      status: json['status'] ?? 'active',
      badge: json['badge'],
      condition: json['condition'],
      rejectionTitle: json['rejectionTitle'],
      rejectionReason: json['rejectionReason'],
      views: json['views'] ?? 0,
      likes: json['likes'] ?? 0,
      comments: json['comments'] ?? 0,
      shares: json['shares'] ?? 0,
    );
  }
}
