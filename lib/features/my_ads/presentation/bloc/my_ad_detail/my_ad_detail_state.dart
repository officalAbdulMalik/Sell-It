import 'package:equatable/equatable.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';

abstract class MyAdDetailState extends Equatable {
  const MyAdDetailState();

  @override
  List<Object?> get props => [];
}

class MyAdDetailInitial extends MyAdDetailState {}

class MyAdDetailLoading extends MyAdDetailState {}

class MyAdDetailLoaded extends MyAdDetailState {
  final MyAdDetailResponseModel detail;

  const MyAdDetailLoaded({required this.detail});

  @override
  List<Object?> get props => [detail];
}

class MyAdDetailError extends MyAdDetailState {
  final String message;

  const MyAdDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}

class MyAdDetailActionLoading extends MyAdDetailState {}

class MyAdDetailActionSuccess extends MyAdDetailState {
  final String message;
  final bool isDeleted;
  final bool isSold;
  final bool isPaused;
  final bool isReactivated;

  const MyAdDetailActionSuccess(
    this.message, {
    this.isDeleted = false,
    this.isSold = false,
    this.isPaused = false,
    this.isReactivated = false,
  });

  @override
  List<Object?> get props => [
        message,
        isDeleted,
        isSold,
        isPaused,
        isReactivated,
      ];
}

class MyAdDetailActionError extends MyAdDetailState {
  final String message;

  const MyAdDetailActionError(this.message);

  @override
  List<Object?> get props => [message];
}
