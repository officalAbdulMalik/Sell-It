import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:equatable/equatable.dart';

abstract class FeedAdState extends Equatable {
  const FeedAdState();
  @override
  List<Object?> get props => [];
}

class FeedAdInitial extends FeedAdState {
  const FeedAdInitial();
}

class FeedAdLoading extends FeedAdState {
  const FeedAdLoading();
}

class FeedAdLoaded extends FeedAdState {
  final FeedItemModel ad;
  final FeedAdSeller seller;

  const FeedAdLoaded({required this.ad, required this.seller});

  @override
  List<Object?> get props => [ad, seller];
}

class FeedAdError extends FeedAdState {
  final String message;
  const FeedAdError(this.message);

  @override
  List<Object?> get props => [message];
}

class FeedAdSeller extends Equatable {
  final String sellerId;
  final String name;
  final String email;

  const FeedAdSeller({
    required this.sellerId,
    required this.name,
    required this.email,
  });

  factory FeedAdSeller.fromJson(Map<String, dynamic> json) => FeedAdSeller(
        sellerId: json['sellerId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );

  @override
  List<Object?> get props => [sellerId, name, email];
}
