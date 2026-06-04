class HomeProductData {
  final String id;
  final String title;
  final String price;
  final String location;
  final String timeAgo;
  final String tag;
  final String imageUrl;

  const HomeProductData({
    this.id = '',
    required this.title,
    required this.price,
    required this.location,
    required this.timeAgo,
    required this.tag,
    required this.imageUrl,
  });
}
