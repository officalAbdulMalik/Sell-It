import 'package:equatable/equatable.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';

abstract class AllListingsState extends Equatable {
  const AllListingsState();
  
  @override
  List<Object?> get props => [];
}

class AllListingsInitial extends AllListingsState {}

class AllListingsLoaded extends AllListingsState {
  final List<ListingData> listings;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final bool isFetchingMore;
  final String? errorMessage;

  const AllListingsLoaded({
    required this.listings,
    required this.currentPage,
    required this.totalPages,
    required this.hasReachedMax,
    this.isFetchingMore = false,
    this.errorMessage,
  });

  AllListingsLoaded copyWith({
    List<ListingData>? listings,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    bool? isFetchingMore,
    String? errorMessage,
  }) {
    return AllListingsLoaded(
      listings: listings ?? this.listings,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        listings,
        currentPage,
        totalPages,
        hasReachedMax,
        isFetchingMore,
        errorMessage,
      ];
}
