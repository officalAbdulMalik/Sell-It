import 'package:cell_it/core/localization/app_locale.dart';

class HomeProductData {
  final String id;
  final String title;
  final String price;
  final String location;
  final String timeAgo;
  final String tag;
  final String imageUrl;
  final String? videoUrl;
  final String sellerId;
  final String address;

  const HomeProductData({
    this.id = '',
    this.sellerId = '',
    this.address = '',
    required this.title,
    required this.price,
    required this.location,
    required this.timeAgo,
    required this.tag,
    required this.imageUrl,
    this.videoUrl,
  });

  String get displayLocation {
    if (location.isNotEmpty && address.isNotEmpty) {
      if (address.toLowerCase().contains(location.toLowerCase())) {
        return address;
      }
      return '$location, $address';
    }
    if (location.isNotEmpty) return location;
    if (address.isNotEmpty) return address;
    return AppLocale.tr.pakistan;
  }
}
